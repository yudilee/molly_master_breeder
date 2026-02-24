import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/strain.dart';
import '../../providers/strain_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

class StrainFormScreen extends StatefulWidget {
  final Strain? strain; // null = create mode

  const StrainFormScreen({super.key, this.strain});

  @override
  State<StrainFormScreen> createState() => _StrainFormScreenState();
}

class _StrainFormScreenState extends State<StrainFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _colorCtrl;
  late TextEditingController _dorsalCtrl;
  late TextEditingController _tailCtrl;
  late TextEditingController _analCtrl;
  late TextEditingController _eyeCtrl;
  late TextEditingController _patternCtrl;
  String? _imagePath;
  bool _saving = false;

  bool get _isEdit => widget.strain != null;

  @override
  void initState() {
    super.initState();
    final s = widget.strain;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _colorCtrl = TextEditingController(text: s?.visualColor ?? '');
    _dorsalCtrl = TextEditingController(text: s?.dorsalFinTraits ?? '');
    _tailCtrl = TextEditingController(text: s?.tailFinTraits ?? '');
    _analCtrl = TextEditingController(text: s?.analFinTraits ?? '');
    _eyeCtrl = TextEditingController(text: s?.eyeColor ?? '');
    _patternCtrl = TextEditingController(text: s?.patternDescription ?? '');
    _imagePath = s?.imagePath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _colorCtrl.dispose();
    _dorsalCtrl.dispose();
    _tailCtrl.dispose();
    _analCtrl.dispose();
    _eyeCtrl.dispose();
    _patternCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final strain = Strain(
      id: widget.strain?.id,
      name: _nameCtrl.text.trim(),
      visualColor: _colorCtrl.text.trim(),
      dorsalFinTraits: _dorsalCtrl.text.trim(),
      tailFinTraits: _tailCtrl.text.trim(),
      analFinTraits: _analCtrl.text.trim(),
      eyeColor: _eyeCtrl.text.trim(),
      patternDescription: _patternCtrl.text.trim(),
      imagePath: _imagePath,
      createdAt: widget.strain?.createdAt,
    );

    final provider = context.read<StrainProvider>();
    if (_isEdit) {
      await provider.updateStrain(strain);
    } else {
      await provider.addStrain(strain);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Strain' : 'New Strain'),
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
                    title: const Text('Delete Strain?'),
                    content: const Text(
                        'This will permanently remove this strain record.'),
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
                    .read<StrainProvider>()
                    .deleteStrain(widget.strain!.id!);
                
                if (!context.mounted) return;
                Navigator.pop(context);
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
              // ── Photo Section ──
              ImagePickerWidget(
                imagePath: _imagePath,
                placeholder: 'Add Strain Photo',
                onImageSelected: (path) => setState(() => _imagePath = path),
              ),
              const SizedBox(height: 24),

              // ── Basic Info ──
              _sectionLabel(context, 'Basic Information'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Strain Name *',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _colorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Visual Color *',
                  prefixIcon: Icon(Icons.palette_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Color is required' : null,
              ),
              const SizedBox(height: 24),

              // ── Fin Traits ──
              _sectionLabel(context, 'Fin Traits'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dorsalCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dorsal Fin Traits',
                  prefixIcon: Icon(Icons.straighten),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tail Fin Traits',
                  hintText: 'e.g. Double Sword, Lyretail',
                  prefixIcon: Icon(Icons.star_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _analCtrl,
                decoration: const InputDecoration(
                  labelText: 'Anal Fin Traits',
                  prefixIcon: Icon(Icons.straighten),
                ),
              ),
              const SizedBox(height: 24),

              // ── Other Details ──
              _sectionLabel(context, 'Other Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _eyeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Eye Color',
                  prefixIcon: Icon(Icons.visibility_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _patternCtrl,
                decoration: const InputDecoration(
                  labelText: 'Pattern Description',
                  prefixIcon: Icon(Icons.texture),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                minLines: 3,
              ),
              const SizedBox(height: 32),

              // ── Save Button ──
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
                      : Text(_isEdit ? 'Update Strain' : 'Save Strain'),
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
