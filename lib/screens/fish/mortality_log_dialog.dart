import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/breeder_fish.dart';
import '../../models/mortality_log.dart';
import '../../providers/fish_provider.dart';
import '../../theme/app_theme.dart';

class MortalityLogDialog extends StatefulWidget {
  final BreederFish fish;

  const MortalityLogDialog({super.key, required this.fish});

  @override
  State<MortalityLogDialog> createState() => _MortalityLogDialogState();
}

class _MortalityLogDialogState extends State<MortalityLogDialog> {
  final _quantityCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final qtyStr = _quantityCtrl.text.trim();
    if (qtyStr.isEmpty) return;
    
    final qty = int.tryParse(qtyStr);
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity greater than 0')),
      );
      return;
    }

    if (qty > widget.fish.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Cannot log more than current quantity (${widget.fish.quantity})')),
      );
      return;
    }

    final log = MortalityLog(
      fishId: widget.fish.id!,
      date: _selectedDate,
      quantity: qty,
      reason: _reasonCtrl.text.trim().isNotEmpty ? _reasonCtrl.text.trim() : null,
    );

    await context.read<FishProvider>().logMortality(widget.fish.id!, log);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mortality logged successfully'),
          backgroundColor: AppTheme.forestGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardDark,
      title: Text('Log Mortality for ${widget.fish.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Current surviving quantity: ${widget.fish.quantity}',
              style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
              trailing: const Icon(Icons.calendar_today, color: AppTheme.accentCyan),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: widget.fish.createdAt,
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _quantityCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of Dead Fish *',
                prefixIcon: Icon(Icons.dangerous),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Reason / Notes (Optional)',
                prefixIcon: Icon(Icons.notes),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
          onPressed: _save,
          child: const Text('Save Log', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
