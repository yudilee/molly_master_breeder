import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../models/water_log.dart';
import '../providers/water_log_provider.dart';
import '../providers/breeding_provider.dart';
import '../providers/fry_provider.dart';
import '../providers/config_provider.dart';

class AddWaterLogSheet extends StatefulWidget {
  final String? initialTankId;
  final String initialTankType; // 'General', 'BreedingPair', 'FryBatch'

  const AddWaterLogSheet({
    super.key,
    this.initialTankId,
    this.initialTankType = 'General',
  });

  @override
  State<AddWaterLogSheet> createState() => _AddWaterLogSheetState();
}

class _AddWaterLogSheetState extends State<AddWaterLogSheet> {
  final _phController = TextEditingController();
  final _tempController = TextEditingController();
  final _ammoniaController = TextEditingController();
  final _nitriteController = TextEditingController();
  final _nitrateController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  late String _tankType;
  String? _selectedTankId;

  @override
  void initState() {
    super.initState();
    _tankType = widget.initialTankType;
    _selectedTankId = widget.initialTankId;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BreedingProvider>().loadPairs();
      context.read<FryProvider>().loadBatches();
    });
  }

  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      if (!mounted) return;
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _submit() {
    final config = context.read<ConfigProvider>();
    double? rawTemp = double.tryParse(_tempController.text);
    double? tempInCelsius;
    
    if (rawTemp != null) {
      if (config.tempUnit == 'Fahrenheit') {
        tempInCelsius = (rawTemp - 32) * 5 / 9;
      } else {
        tempInCelsius = rawTemp;
      }
    }

    final log = WaterLog(
      id: const Uuid().v4(),
      date: _selectedDate,
      ph: double.tryParse(_phController.text),
      temperature: tempInCelsius,
      ammonia: double.tryParse(_ammoniaController.text),
      nitrite: double.tryParse(_nitriteController.text),
      nitrate: double.tryParse(_nitrateController.text),
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      tankId: _tankType == 'General' ? null : _selectedTankId,
      tankType: _tankType,
      createdAt: DateTime.now(),
    );

    context.read<WaterLogProvider>().addLog(log);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigProvider>();
    final tempSuffix = config.tempUnit == 'Celsius' ? '°C' : '°F';

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('New Water Quality Log', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectDateTime,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.accentCyan.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.accentCyan.withOpacity(0.05),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 18, color: AppTheme.accentCyan),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('EEE, MMM dd, yyyy • HH:mm').format(_selectedDate),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    const Text('Change', style: TextStyle(color: AppTheme.accentCyan, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // ── Tank Selector ──
            if (widget.initialTankId == null) ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _tankType,
                      decoration: AppTheme.inputDecoration('Log Type'),
                      items: const [
                        DropdownMenuItem(value: 'General', child: Text('General Tank')),
                        DropdownMenuItem(value: 'BreedingPair', child: Text('Breeding Pair')),
                        DropdownMenuItem(value: 'FryBatch', child: Text('Fry Batch')),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _tankType = val!;
                          _selectedTankId = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
              if (_tankType != 'General') ...[
                const SizedBox(height: 12),
                if (_tankType == 'BreedingPair')
                  Consumer<BreedingProvider>(
                    builder: (context, provider, _) => DropdownButtonFormField<String>(
                      value: _selectedTankId,
                      decoration: AppTheme.inputDecoration('Select Pair'),
                      items: provider.pairs
                          .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(p.strainName ?? 'Unnamed Pair'),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedTankId = val),
                    ),
                  )
                else
                  Consumer<FryProvider>(
                    builder: (context, provider, _) => DropdownButtonFormField<String>(
                      value: _selectedTankId,
                      decoration: AppTheme.inputDecoration('Select Batch'),
                      items: provider.batches
                          .map((b) => DropdownMenuItem(
                                value: b.id,
                                child: Text(b.strainName ?? 'Unnamed Batch'),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedTankId = val),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
            ] else ...[
              // Show read-only tank info if pre-filled
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      _tankType == 'BreedingPair' ? Icons.favorite : Icons.child_care,
                      size: 18,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _tankType == 'BreedingPair' ? 'Target: Breeding Pair' : 'Target: Fry Batch',
                      style: const TextStyle(color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            Row(
              children: [
                Expanded(child: _buildField(_phController, 'pH', Icons.science)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(_tempController, 'Temp ($tempSuffix)', Icons.thermostat)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildField(_ammoniaController, 'Ammonia', Icons.warning_amber)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(_nitriteController, 'Nitrite', Icons.warning_amber)),
              ],
            ),
            const SizedBox(height: 12),
            _buildField(_nitrateController, 'Nitrate', Icons.warning_amber),
            const SizedBox(height: 12),
            _buildField(_notesController, 'Notes', Icons.note, maxLines: 2),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              style: AppTheme.primaryButtonStyle.copyWith(
                minimumSize: WidgetStateProperty.all(const Size(double.infinity, 50)),
              ),
              child: const Text('Save Log'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: maxLines == 1 ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: AppTheme.inputDecoration(label).copyWith(
        prefixIcon: Icon(icon, size: 20),
      ),
      maxLines: maxLines,
    );
  }
}
