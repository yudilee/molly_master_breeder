import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/fry_batch.dart';
import '../../providers/fry_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

class FryFormScreen extends StatefulWidget {
  final FryBatch? batch; // null = create mode

  const FryFormScreen({super.key, this.batch});

  @override
  State<FryFormScreen> createState() => _FryFormScreenState();
}

class _FryFormScreenState extends State<FryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPairId;
  DateTime _birthDate = DateTime.now();
  late TextEditingController _countCtrl;
  String? _imagePath;
  bool _saving = false;

  bool get _isEdit => widget.batch != null;

  @override
  void initState() {
    super.initState();
    final b = widget.batch;
    _selectedPairId = b?.breedingPairId;
    _birthDate = b?.birthDate ?? DateTime.now();
    _countCtrl =
        TextEditingController(text: b?.initialCount.toString() ?? '');
    _imagePath = b?.imagePath;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BreedingProvider>().loadPairs();
    });
  }

  @override
  void dispose() {
    _countCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.deepWaterBlue,
              surface: AppTheme.cardDark,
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

    final batch = FryBatch(
      id: widget.batch?.id,
      breedingPairId: _selectedPairId,
      birthDate: _birthDate,
      initialCount: int.tryParse(_countCtrl.text.trim()) ?? 0,
      imagePath: _imagePath,
      createdAt: widget.batch?.createdAt,
    );

    final provider = context.read<FryProvider>();
    if (_isEdit) {
      await provider.updateBatch(batch);
    } else {
      await provider.addBatch(batch);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Fry Batch' : 'New Fry Batch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => HelpDialog.show(context, AppHelp.genericForm),
            tooltip: 'Form Help',
          ),
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.errorRed),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppTheme.cardDark,
                    title: const Text('Delete Batch?'),
                    content: const Text(
                        'This will permanently remove this fry batch and all its updates.'),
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
                
                await context
                    .read<FryProvider>()
                    .deleteBatch(widget.batch!.id!);
                    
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
              // ── Batch Photo ──
              ImagePickerWidget(
                imagePath: _imagePath,
                placeholder: 'Add Batch Photo',
                onImageSelected: (path) => setState(() => _imagePath = path),
              ),
              const SizedBox(height: 24),

              // ── Breeding Pair ──
              _sectionLabel(context, 'Breeding Pair'),
              const SizedBox(height: 12),
              Consumer<BreedingProvider>(
                builder: (context, breedProv, _) {
                  return DropdownButtonFormField<String>(
                    value: _selectedPairId,
                    decoration: const InputDecoration(
                      labelText: 'Select Parent Pair',
                      prefixIcon: Icon(Icons.favorite_outline),
                    ),
                    dropdownColor: AppTheme.cardDark,
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('No Pair Selected'),
                      ),
                      ...breedProv.pairs.map((p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                                '${p.maleFish?.name ?? "Unknown"} × ${p.femaleFishes?.map((f) => f.name).join(", ") ?? "Unknown"}'),
                          )),
                    ],
                    onChanged: (v) => setState(() => _selectedPairId = v),
                  );
                },
              ),
              const SizedBox(height: 24),

              // ── Birth Info ──
              _sectionLabel(context, 'Birth Information'),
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
                        dateFormat.format(_birthDate),
                        style:
                            const TextStyle(color: AppTheme.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _countCtrl,
                decoration: const InputDecoration(
                  labelText: 'Initial Fry Count *',
                  prefixIcon: Icon(Icons.tag),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (int.tryParse(v.trim()) == null) return 'Enter a number';
                  return null;
                },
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
                      : Text(_isEdit ? 'Update Batch' : 'Save Batch'),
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
