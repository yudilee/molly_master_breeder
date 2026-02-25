import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/treatment_log.dart';
import '../../providers/treatment_provider.dart';
import '../../theme/app_theme.dart';

class AddTreatmentSheet extends StatefulWidget {
  final String? initialTankId;
  final String? initialFishId;

  const AddTreatmentSheet({
    Key? key,
    this.initialTankId,
    this.initialFishId,
  }) : super(key: key);

  @override
  State<AddTreatmentSheet> createState() => _AddTreatmentSheetState();
}

class _AddTreatmentSheetState extends State<AddTreatmentSheet> {
  final _formKey = GlobalKey<FormState>();
  
  late String _diseaseName = '';
  late String _medication = '';
  late String _dosage = '';
  late String _status = 'Active';
  late DateTime _startDate;
  DateTime? _endDate;
  String? _notes;

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now();
  }

  void _saveTreatment() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final log = TreatmentLog(
        id: '', // Will be assigned by DB
        tankId: widget.initialTankId,
        fishId: widget.initialFishId,
        diseaseName: _diseaseName,
        medication: _medication,
        dosage: _dosage,
        startDate: _startDate,
        endDate: _status == 'Completed' ? (_endDate ?? DateTime.now()) : _endDate,
        status: _status,
        notes: _notes,
        createdAt: DateTime.now(),
      );
      
      context.read<TreatmentProvider>().addTreatment(log);
      Navigator.pop(context);
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      if (!context.mounted) return;
      final timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_startDate),
      );
      if (timePicked != null) {
        setState(() {
          _startDate = DateTime(picked.year, picked.month, picked.day, timePicked.hour, timePicked.minute);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      color: AppTheme.surfaceDark,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Log Treatment',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Disease/Condition *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _diseaseName = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Medication *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _medication = v!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Dosage (e.g. 5ml/10gal) *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _dosage = v!,
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      dropdownColor: AppTheme.cardDark,
                      items: ['Active', 'Completed', 'Failed'].map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (v) => setState(() => _status = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickStartDate,
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(DateFormat('MMM dd, HH:mm').format(_startDate)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentCyan,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Notes (Optional)'),
                maxLines: 2,
                onSaved: (v) => _notes = v,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveTreatment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentCyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save Treatment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
