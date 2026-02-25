import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/breeder_fish.dart';
import '../../providers/fish_provider.dart';
import '../../providers/strain_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/tank_provider.dart';
import '../tank/tank_form_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';
import 'package:intl/intl.dart';
import '../../database/db_helper.dart';
import '../../models/tank.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

class FishFormScreen extends StatefulWidget {
  final BreederFish? fish;
  final BreederFish? initialBulkSource;

  const FishFormScreen({super.key, this.fish, this.initialBulkSource});

  @override
  State<FishFormScreen> createState() => _FishFormScreenState();
}

class _FishFormScreenState extends State<FishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _characteristicsCtrl;
  String? _imagePath;
  String _gender = 'Male';
  String? _strainId;
  DateTime? _birthDate;
  String _origin = 'Bought';
  String? _sourceBatchId;
  String? _tankId;
  bool _saving = false;
  bool _isBulk = false;
  late TextEditingController _quantityCtrl;

  bool get _isEdit => widget.fish != null;

  @override
  void initState() {
    super.initState();
    final f = widget.fish;
    _nameCtrl = TextEditingController(text: f?.name ?? '');
    _characteristicsCtrl =
        TextEditingController(text: f?.physicalCharacteristics ?? '');
    _imagePath = f?.imagePath;
    if (f != null) {
      _gender = f.gender;
      _strainId = f.strainId;
      _birthDate = f.birthDate;
      _origin = f.origin;
      _sourceBatchId = f.sourceBatchId;
      _tankId = f.tankId;
      _isBulk = f.isBulk;
      _quantityCtrl = TextEditingController(text: f.quantity.toString());
    } else if (widget.initialBulkSource != null) {
      final b = widget.initialBulkSource!;
      _strainId = b.strainId;
      _birthDate = b.birthDate;
      _origin = b.origin;
      _sourceBatchId = b.sourceBatchId;
      _tankId = b.tankId;
      _isBulk = false; 
      _quantityCtrl = TextEditingController(text: '1');
    } else {
      _quantityCtrl = TextEditingController(text: '1');
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FryProvider>().loadBatches();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _characteristicsCtrl.dispose();
    _quantityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accentCyan,
              onPrimary: AppTheme.deepOcean,
              surface: AppTheme.cardDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final fish = BreederFish(
      id: widget.fish?.id,
      strainId: _strainId,
      name: _nameCtrl.text.trim(),
      gender: _gender,
      birthDate: _birthDate,
      physicalCharacteristics: _characteristicsCtrl.text.trim(),
      imagePath: _imagePath,
      origin: _origin,
      sourceBatchId: _origin == 'Bred' ? _sourceBatchId : null,
      createdAt: widget.fish?.createdAt,
      tankId: _tankId,
      isBulk: _isBulk,
      quantity: _isBulk ? (int.tryParse(_quantityCtrl.text.trim()) ?? 1) : 1,
    );

    final provider = context.read<FishProvider>();
    if (_isEdit) {
      await provider.updateFish(fish);
    } else if (widget.initialBulkSource != null) {
      await provider.extractFishFromBulk(widget.initialBulkSource!.id!, fish);
    } else {
      await provider.addFish(fish);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _autoGenerateTank() async {
    final db = DBHelper();
    final name = await db.generateTankName('Grow-out');
    final tank = Tank(
      name: name,
      type: 'Grow-out',
      createdAt: DateTime.now(),
    );
    if (!mounted) return;
    final provider = context.read<TankProvider>();
    await provider.addTank(tank);
    final newTank = provider.tanks.firstWhere((t) => t.name == name);
    setState(() => _tankId = newTank.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Created and assigned $name')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strains = context.watch<StrainProvider>().strains;
    final tanks = context.watch<TankProvider>().tanks;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Fish' : 'New Breeder Fish'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => HelpDialog.show(context, AppHelp.fishDetail),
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
                    title: const Text('Delete Fish?'),
                    content: const Text(
                        'This will permanently remove this fish record.\nIf it is used in a Breeding Pair, it will be cascaded and deleted from that pair.'),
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

                await context.read<FishProvider>().deleteFish(widget.fish!.id!);

                if (!context.mounted) return;
                Navigator.pop(context); // back to list
                Navigator.pop(context); // close form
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
                placeholder: 'Add Fish Photo',
                onImageSelected: (path) => setState(() => _imagePath = path),
              ),
              const SizedBox(height: 24),

              // ── Basic Details ──
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Fish Identifier / Name *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),

              if (!_isEdit) ...[
                 SwitchListTile(
                  title: const Text('Bulk Entry'),
                  subtitle: const Text('Register multiple fish together'),
                  value: _isBulk,
                  onChanged: (val) {
                    setState(() {
                      _isBulk = val;
                      if (!val) _quantityCtrl.text = '1';
                      if (val) _gender = 'Mixed';
                    });
                  },
                  activeColor: AppTheme.accentCyan,
                  contentPadding: EdgeInsets.zero,
                ),
                if (_isBulk) ...[
                  TextFormField(
                    controller: _quantityCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total Quantity *',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    validator: (v) {
                      if (!_isBulk) return null;
                      if (v == null || v.isEmpty) return 'Required';
                      final num = int.tryParse(v);
                      if (num == null || num < 1) return 'Must be >= 1';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ],
              
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(
                  labelText: 'Gender *',
                  prefixIcon: Icon(Icons.transgender),
                ),
                items: [
                  const DropdownMenuItem(value: 'Male', child: Text('Male')),
                  const DropdownMenuItem(value: 'Female', child: Text('Female')),
                  if (_isBulk) const DropdownMenuItem(value: 'Mixed', child: Text('Mixed')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _gender = val);
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String?>(
                value: _strainId,
                decoration: const InputDecoration(
                  labelText: 'Fish Strain (Optional)',
                  prefixIcon: Icon(Icons.pets),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None / Unknown')),
                  ...strains.map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(s.name),
                      ))
                ],
                onChanged: (val) => setState(() => _strainId = val),
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Birth Date (Age)',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  child: Text(
                    _birthDate != null
                        ? DateFormat('MMM d, yyyy').format(_birthDate!)
                        : 'Select Date',
                    style: TextStyle(
                      color: _birthDate != null ? Colors.white : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _characteristicsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Physical Characteristics',
                  hintText: 'e.g. Extra large dorsal, strong color',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                minLines: 3,
              ),
              const SizedBox(height: 16),
              
              // ── Tank Assignment ──
              Row(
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
                        ...tanks.map((t) => DropdownMenuItem(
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
              ),
              const SizedBox(height: 16),

              // ── Origin Tracking ──
              DropdownButtonFormField<String>(
                value: _origin,
                decoration: const InputDecoration(
                  labelText: 'Fish Origin',
                  prefixIcon: Icon(Icons.outbond),
                ),
                items: const [
                  DropdownMenuItem(value: 'Bought', child: Text('Bought / External')),
                  DropdownMenuItem(value: 'Bred', child: Text('Bred In-House')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _origin = val);
                },
              ),
              if (_origin == 'Bred') ...[
                const SizedBox(height: 16),
                Consumer<FryProvider>(
                  builder: (context, fryProv, _) {
                    return DropdownButtonFormField<String?>(
                      value: _sourceBatchId,
                      decoration: const InputDecoration(
                        labelText: 'Source Fry Batch (Optional)',
                        prefixIcon: Icon(Icons.waves),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Unknown Batch')),
                        ...fryProv.batches.map((b) => DropdownMenuItem(
                              value: b.id,
                              child: Text('${b.maleName ?? "?"} × ${b.femaleName ?? "?"} (${DateFormat("MMM d, yyyy").format(b.birthDate)})'),
                            ))
                      ],
                      onChanged: (val) => setState(() => _sourceBatchId = val),
                    );
                  },
                ),
              ],
              const SizedBox(height: 32),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                   onPressed: _saving ? null : _save,
                   style: ElevatedButton.styleFrom(
                     backgroundColor: _gender == 'Male' ? Colors.blue.withOpacity(0.8) : Colors.pink.withOpacity(0.8),
                   ),
                   child: _saving
                       ? const SizedBox(
                           height: 20,
                           width: 20,
                           child: CircularProgressIndicator(
                             color: Colors.white,
                             strokeWidth: 2,
                           ),
                         )
                       : Text(_isEdit ? 'Update Fish' : 'Save Fish', 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
