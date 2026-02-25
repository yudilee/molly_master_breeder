import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/inventory_item.dart';
import '../../providers/inventory_provider.dart';
import '../../theme/app_theme.dart';

class AddInventoryDialog extends StatefulWidget {
  final InventoryItem? item;

  const AddInventoryDialog({super.key, this.item});

  @override
  State<AddInventoryDialog> createState() => _AddInventoryDialogState();
}

class _AddInventoryDialogState extends State<AddInventoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _totalCtrl;
  late TextEditingController _currentCtrl;
  late TextEditingController _unitCtrl;
  late TextEditingController _dailyRateCtrl;
  late TextEditingController _notesCtrl;
  String _selectedType = 'Food';

  final List<String> _types = ['Food', 'Medication', 'Equipment'];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item?.itemName ?? '');
    _totalCtrl = TextEditingController(text: widget.item?.totalQuantity.toString() ?? '');
    _currentCtrl = TextEditingController(text: widget.item?.currentQuantity.toString() ?? '');
    _unitCtrl = TextEditingController(text: widget.item?.unit ?? 'grams');
    _dailyRateCtrl = TextEditingController(text: widget.item?.dailyConsumptionRate.toString() ?? '0');
    _notesCtrl = TextEditingController(text: widget.item?.notes ?? '');
    _selectedType = widget.item?.type ?? 'Food';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _totalCtrl.dispose();
    _currentCtrl.dispose();
    _unitCtrl.dispose();
    _dailyRateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final item = InventoryItem(
        id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        itemName: _nameCtrl.text,
        type: _selectedType,
        totalQuantity: double.parse(_totalCtrl.text),
        currentQuantity: double.parse(_currentCtrl.text),
        unit: _unitCtrl.text,
        dailyConsumptionRate: double.tryParse(_dailyRateCtrl.text) ?? 0,
        notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
        lastUpdated: DateTime.now(),
      );

      final provider = context.read<InventoryProvider>();
      if (widget.item == null) {
        provider.addItem(item);
      } else {
        provider.updateItem(item);
      }
      Navigator.pop(context);
    }
  }

  void _delete() {
    if (widget.item?.id != null) {
      context.read<InventoryProvider>().deleteItem(widget.item!.id!);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.item == null ? 'Add Inventory' : 'Edit Inventory',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: AppTheme.inputDecoration('Type'),
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) => setState(() => _selectedType = val!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: AppTheme.inputDecoration('Item Name (e.g., Bloodworms)'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _totalCtrl,
                      decoration: AppTheme.inputDecoration('Initial/Total Qty'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _unitCtrl,
                      decoration: AppTheme.inputDecoration('Unit (e.g. g)'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _currentCtrl,
                decoration: AppTheme.inputDecoration('Current Remaining Qty'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dailyRateCtrl,
                decoration: AppTheme.inputDecoration('Est. Daily Consumption Rate').copyWith(
                  helperText: 'Used to auto-calculate empty date',
                  helperStyle: const TextStyle(color: AppTheme.textMuted),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesCtrl,
                decoration: AppTheme.inputDecoration('Notes (Optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (widget.item != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppTheme.errorRed),
                      onPressed: _delete,
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan, foregroundColor: Colors.white),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
