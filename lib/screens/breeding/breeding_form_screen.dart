import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/breeding_pair.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/strain_provider.dart';
import '../../providers/fish_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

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
  
  DateTime? _startDate;
  String? _imagePath;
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
      _startDate = p.startDate;
      _imagePath = p.imagePath;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StrainProvider>().loadStrains();
      context.read<FishProvider>().loadFishes();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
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
      setState(() => _startDate = picked);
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
      startDate: _startDate,
      imagePath: _imagePath,
      createdAt: widget.pair?.createdAt,
    );

    final provider = context.read<BreedingProvider>();
    if (_isEdit) {
      await provider.updatePair(pair);
    } else {
      await provider.addPair(pair);
    }

    if (mounted) Navigator.pop(context);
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
                        _startDate != null
                            ? dateFormat.format(_startDate!)
                            : 'Select Start Date',
                        style: TextStyle(
                          color: _startDate != null
                              ? AppTheme.textPrimary
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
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
