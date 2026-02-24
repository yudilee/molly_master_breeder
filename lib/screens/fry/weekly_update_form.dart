import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/weekly_update.dart';
import '../../providers/fry_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_picker_widget.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

class WeeklyUpdateForm extends StatefulWidget {
  final String fryBatchId;
  final int weekNumber;
  final WeeklyUpdate? update; // null = create mode

  const WeeklyUpdateForm({
    super.key,
    required this.fryBatchId,
    required this.weekNumber,
    this.update,
  });

  @override
  State<WeeklyUpdateForm> createState() => _WeeklyUpdateFormState();
}

class _WeeklyUpdateFormState extends State<WeeklyUpdateForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _maleCountCtrl;
  late TextEditingController _femaleCountCtrl;
  late TextEditingController _survivalCtrl;
  late TextEditingController _avgSizeCtrl;
  late TextEditingController _maxSizeCtrl;
  late TextEditingController _minSizeCtrl;
  late TextEditingController _notesCtrl;
  String? _bestQualityImage;
  bool _saving = false;

  bool get _isEdit => widget.update != null;

  @override
  void initState() {
    super.initState();
    final u = widget.update;
    _maleCountCtrl =
        TextEditingController(text: u != null ? u.maleCount.toString() : '');
    _femaleCountCtrl =
        TextEditingController(text: u != null ? u.femaleCount.toString() : '');
    _survivalCtrl = TextEditingController(
        text: u != null ? u.survivalRate.toString() : '');
    _avgSizeCtrl =
        TextEditingController(text: u != null ? u.avgSize.toString() : '');
    _maxSizeCtrl =
        TextEditingController(text: u != null ? u.maxSize.toString() : '');
    _minSizeCtrl =
        TextEditingController(text: u != null ? u.minSize.toString() : '');
    _notesCtrl = TextEditingController(text: u?.notes ?? '');
    _bestQualityImage = u?.bestQualityImage;
  }

  @override
  void dispose() {
    _maleCountCtrl.dispose();
    _femaleCountCtrl.dispose();
    _survivalCtrl.dispose();
    _avgSizeCtrl.dispose();
    _maxSizeCtrl.dispose();
    _minSizeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final update = WeeklyUpdate(
      id: widget.update?.id,
      fryBatchId: widget.fryBatchId,
      weekNumber: widget.weekNumber,
      maleCount: int.tryParse(_maleCountCtrl.text.trim()) ?? 0,
      femaleCount: int.tryParse(_femaleCountCtrl.text.trim()) ?? 0,
      survivalRate: double.tryParse(_survivalCtrl.text.trim()) ?? 0.0,
      avgSize: double.tryParse(_avgSizeCtrl.text.trim()) ?? 0.0,
      maxSize: double.tryParse(_maxSizeCtrl.text.trim()) ?? 0.0,
      minSize: double.tryParse(_minSizeCtrl.text.trim()) ?? 0.0,
      bestQualityImage: _bestQualityImage,
      notes: _notesCtrl.text.trim(),
      createdAt: widget.update?.createdAt,
    );

    final provider = context.read<FryProvider>();
    if (_isEdit) {
      await provider.updateWeeklyUpdate(update);
    } else {
      await provider.addWeeklyUpdate(update);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${_isEdit ? "Edit" : "Add"} Week ${widget.weekNumber}'),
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
                    title: const Text('Delete Update?'),
                    content: const Text(
                        'This will remove this weekly update permanently.'),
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
                
                await context.read<FryProvider>().deleteWeeklyUpdate(
                    widget.update!.id!, widget.fryBatchId);
                    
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
              // ── Week Badge ──
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Week ${widget.weekNumber} – ${_monthLabel(widget.weekNumber)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Gender Ratio ──
              _sectionLabel(context, 'Gender Ratio'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _maleCountCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Male ♂',
                        prefixIcon: Icon(Icons.male,
                            color: Colors.lightBlueAccent),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _femaleCountCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Female ♀',
                        prefixIcon:
                            Icon(Icons.female, color: Colors.pinkAccent),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Survival & Sizes ──
              _sectionLabel(context, 'Growth Metrics'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _survivalCtrl,
                decoration: const InputDecoration(
                  labelText: 'Survival Rate (%)',
                  prefixIcon:
                      Icon(Icons.trending_up, color: AppTheme.successGreen),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _avgSizeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Average Size (cm)',
                  prefixIcon: Icon(Icons.straighten),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _maxSizeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Max (Giant) cm',
                        prefixIcon: Icon(Icons.arrow_upward,
                            color: AppTheme.warningAmber),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minSizeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Min (Runt) cm',
                        prefixIcon:
                            Icon(Icons.arrow_downward, color: AppTheme.errorRed),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Best Quality Photo ──
              _sectionLabel(context, 'Best Quality – Grooming Candidate'),
              const SizedBox(height: 8),
              Text(
                'Highlight the fry with the best pattern potential.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.warningAmber.withOpacity(0.4),
                    width: 2,
                  ),
                ),
                child: ImagePickerWidget(
                  imagePath: _bestQualityImage,
                  placeholder: '⭐ Add Best Quality Photo',
                  height: 180,
                  onImageSelected: (path) =>
                      setState(() => _bestQualityImage = path),
                ),
              ),
              const SizedBox(height: 24),

              // ── Notes ──
              _sectionLabel(context, 'Notes'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observations',
                  prefixIcon: Icon(Icons.notes),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                minLines: 2,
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
                      : Text(_isEdit ? 'Update Week' : 'Save Week'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _monthLabel(int week) {
    if (week <= 4) return 'Month 1';
    if (week <= 8) return 'Month 2';
    if (week <= 12) return 'Month 3';
    return 'Month 4';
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
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: AppTheme.accentCyan),
          ),
        ),
      ],
    );
  }
}
