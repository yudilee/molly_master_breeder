import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/breeding_pair.dart';
import '../../models/breeder_fish.dart';
import '../../models/strain.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/strain_provider.dart';
import '../../providers/fish_provider.dart';
import '../../providers/tank_provider.dart';
import '../tank/tank_form_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/genetic_prediction_dialog.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';
import '../../database/db_helper.dart';
import '../../models/tank.dart';
import '../../providers/task_provider.dart';
import '../../models/task_reminder.dart';

class BreedingFormScreen extends StatefulWidget {
  final BreedingPair? pair;

  const BreedingFormScreen({super.key, this.pair});

  @override
  State<BreedingFormScreen> createState() => _BreedingFormScreenState();
}

class _BreedingFormScreenState extends State<BreedingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedStrainId;
  String? _maleFishId;
  List<String?> _femaleFishIds = [null]; // Start with 1 empty slot
  
  DateTime _pairDate = DateTime.now();
  String? _imagePath;
  String? _tankId;
  bool _scheduleReminder = true;
  bool _saving = false;

  bool get _isEdit => widget.pair != null;

  @override
  void initState() {
    super.initState();
    final p = widget.pair;
    if (p != null) {
      _selectedStrainId = p.strainId;
      _maleFishId = p.maleFishId;
      if (p.femaleFishIds.isNotEmpty) {
        _femaleFishIds = List<String?>.from(p.femaleFishIds);
      }
      _pairDate = p.startDate ?? DateTime.now();
      _imagePath = p.imagePath;
      _tankId = p.tankId;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StrainProvider>().loadStrains();
      context.read<FishProvider>().loadFishes();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pairDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accentCyan,
              surface: AppTheme.cardDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _pairDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Clean nulls from female list
    final cleanFemaleIds = _femaleFishIds.where((id) => id != null).cast<String>().toList();
    if (cleanFemaleIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one Female Fish')),
      );
      return;
    }
    
    setState(() => _saving = true);

    final pair = BreedingPair(
      id: widget.pair?.id,
      strainId: _selectedStrainId,
      maleFishId: _maleFishId!, // Validated by form
      femaleFishIds: cleanFemaleIds,
      startDate: _pairDate,
      imagePath: _imagePath,
      createdAt: widget.pair?.createdAt,
      tankId: _tankId,
    );

    final provider = context.read<BreedingProvider>();
    if (!_isEdit) {
      final pairId = await provider.addPair(pair);
      if (_scheduleReminder) {
        final allFishes = context.read<FishProvider>().fishes;
        final maleFish = allFishes.firstWhere((f) => f.id == _maleFishId);
        final task = TaskReminder(
          title: 'Separate Breeding Pair: ${maleFish.name} + ...',
          notes: 'Check if female is pregnant or if pairing was successful.',
          dueDate: DateTime.now().add(const Duration(days: 14)),
          sourceId: pairId,
          createdAt: DateTime.now(),
        );
        await context.read<TaskProvider>().addTask(task);
      }
    } else {
      await provider.updatePair(pair);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _autoGenerateTank() async {
    final db = DBHelper();
    final name = await db.generateTankName('Breeding');
    final tank = Tank(
      name: name,
      type: 'Breeding',
      createdAt: DateTime.now(),
    );
    if (!mounted) return;
    final provider = context.read<TankProvider>();
    await provider.addTank(tank);
    // Find the newly added tank ID
    final newTank = provider.tanks.firstWhere((t) => t.name == name);
    setState(() => _tankId = newTank.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Created and assigned $name')),
    );
  }

  void _showGeneticPrediction() {
    if (_maleFishId == null || _femaleFishIds.isEmpty || _femaleFishIds.first == null) return;

    final fishProv = context.read<FishProvider>();
    final strainProv = context.read<StrainProvider>();

    final maleMatch = fishProv.fishes.where((f) => f.id == _maleFishId);
    final male = maleMatch.isNotEmpty ? maleMatch.first : null;

    final femaleMatch = fishProv.fishes.where((f) => f.id == _femaleFishIds.first);
    final female = femaleMatch.isNotEmpty ? femaleMatch.first : null;

    if (male == null || female == null || male.strainId == null || female.strainId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Both fish must have a documented Strain to predict traits.')),
      );
      return;
    }

    final maleStrain = strainProv.getStrainById(male.strainId!);
    final femaleStrain = strainProv.getStrainById(female.strainId!);

    if (maleStrain == null || femaleStrain == null) {
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => GeneticPredictionDialog(
        maleFish: male,
        femaleFish: female,
        maleStrain: maleStrain,
        femaleStrain: femaleStrain,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    final allFishes = context.watch<FishProvider>().fishes;
    final males = allFishes.where((f) => f.gender == 'Male').toList();
    final females = allFishes.where((f) => f.gender == 'Female').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Pair' : 'New Breeding Pair'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => HelpDialog.show(context, AppHelp.breedingDetail),
            tooltip: 'Screen Help',
          ),
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.errorRed),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppTheme.cardDark,
                    title: const Text('Delete Pair?'),
                    content: const Text(
                        'This will permanently remove this breeding pair.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete',
                            style: TextStyle(color: AppTheme.errorRed)),
                      ),
                    ],
                  ),
                );
                
                if (confirm != true || !context.mounted) return;
                
                await context.read<BreedingProvider>().deletePair(widget.pair!.id!);
                    
                if (!context.mounted) return;
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ImagePickerWidget(
                imagePath: _imagePath,
                placeholder: 'Add Pair Photo',
                onImageSelected: (path) => setState(() => _imagePath = path),
              ),
              const SizedBox(height: 24),

              // ── Strain Selection ──
              _sectionLabel(context, 'Strain'),
              const SizedBox(height: 12),
              Consumer<StrainProvider>(
                builder: (context, strainProv, _) {
                  return DropdownButtonFormField<String>(
                    value: _selectedStrainId,
                    decoration: const InputDecoration(
                      labelText: 'Select Strain',
                      prefixIcon: Icon(Icons.pets),
                    ),
                    dropdownColor: AppTheme.cardDark,
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('No Strain'),
                      ),
                      ...strainProv.strains.map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name),
                          )),
                    ],
                    onChanged: (v) => setState(() => _selectedStrainId = v),
                  );
                },
              ),
              const SizedBox(height: 24),

              // ── Male Info ──
              _sectionLabel(context, 'Male (♂)'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _maleFishId,
                decoration: const InputDecoration(
                  labelText: 'Select Male Breeder *',
                  prefixIcon: Icon(Icons.male, color: Colors.blue),
                ),
                dropdownColor: AppTheme.cardDark,
                items: males.map((m) => DropdownMenuItem(
                  value: m.id,
                  child: Text('${m.name} ${m.strainName != null ? "(${m.strainName})" : ""}'),
                )).toList(),
                validator: (v) => v == null ? 'Please select a male fish' : null,
                onChanged: (v) => setState(() => _maleFishId = v),
              ),
              const SizedBox(height: 24),

              // ── Female Info ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionLabel(context, 'Female(s) (♀)'),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _femaleFishIds.add(null);
                      });
                    },
                    icon: const Icon(Icons.add_circle_outline, color: Colors.pink, size: 18),
                    label: const Text('Add Female', style: TextStyle(color: Colors.pink)),
                  )
                ],
              ),
              const SizedBox(height: 12),
              ...List.generate(_femaleFishIds.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _femaleFishIds[index],
                          decoration: InputDecoration(
                            labelText: 'Select Female Breeder ${index + 1} *',
                            prefixIcon: const Icon(Icons.female, color: Colors.pink),
                          ),
                          dropdownColor: AppTheme.cardDark,
                          items: females.map((f) => DropdownMenuItem(
                            value: f.id,
                            child: Text('${f.name} ${f.strainName != null ? "(${f.strainName})" : ""}'),
                          )).toList(),
                          validator: (v) => v == null && _femaleFishIds.length == 1 
                              ? 'Select at least one female' : null,
                          onChanged: (v) {
                            setState(() => _femaleFishIds[index] = v);
                          },
                        ),
                      ),
                      if (_femaleFishIds.length > 1)
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: AppTheme.textMuted),
                          onPressed: () {
                            setState(() {
                              _femaleFishIds.removeAt(index);
                            });
                          },
                        )
                    ],
                  ),
                );
              }),
              
              if (_maleFishId != null && _femaleFishIds.isNotEmpty && _femaleFishIds.first != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                  child: ElevatedButton.icon(
                    onPressed: _showGeneticPrediction,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Predict Offspring Traits'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentCyan.withOpacity(0.2),
                      foregroundColor: AppTheme.accentCyan,
                      elevation: 0,
                      side: const BorderSide(color: AppTheme.accentCyan),
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // ── Breeding Date ──
              _sectionLabel(context, 'Breeding Date'),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.dividerColor.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: AppTheme.textMuted),
                      const SizedBox(width: 12),
                      Text(
                        _pairDate != null
                            ? dateFormat.format(_pairDate!)
                            : 'Select Start Date',
                        style: TextStyle(
                          color: _pairDate != null
                              ? AppTheme.textPrimary
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // ── Tank Assignment ──
              _sectionLabel(context, 'Location'),
              const SizedBox(height: 12),
              Consumer<TankProvider>(
                builder: (context, tankProv, _) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          value: _tankId,
                          decoration: const InputDecoration(
                            labelText: 'Assigned Tank *',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          dropdownColor: AppTheme.cardDark,
                          items: [
                            ...tankProv.tanks.map((t) => DropdownMenuItem(
                                  value: t.id,
                                  child: Text('${t.name} (${t.type})'),
                                ))
                          ],
                          validator: (v) => v == null ? 'Please assign a tank' : null,
                          onChanged: (val) => setState(() => _tankId = val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _autoGenerateTank,
                        icon: const Icon(Icons.auto_awesome, color: AppTheme.accentCyan),
                        tooltip: 'Auto-generate Tank',
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TankFormScreen()),
                          );
                        },
                        icon: const Icon(Icons.add_circle_outline, color: AppTheme.accentCyan),
                        tooltip: 'Create New Tank',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _scheduleReminder,
                onChanged: (val) => setState(() => _scheduleReminder = val ?? false),
                title: const Text('Auto-schedule "Separate Pair" reminder'),
                subtitle: const Text('Adds a task to your schedule in 14 days'),
                activeColor: AppTheme.accentCyan,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 32),

              // ── Save ──
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(_isEdit ? 'Update Pair' : 'Save Pair',
                             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppTheme.greenGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(color: AppTheme.accentCyan),
        ),
      ],
    );
  }
}
