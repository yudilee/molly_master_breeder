import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../models/sale_record.dart';
import '../../models/breeder_fish.dart';
import '../../models/fry_batch.dart';
import '../../providers/sales_provider.dart';
import '../../providers/fish_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/config_provider.dart';

class SaleFormScreen extends StatefulWidget {
  final dynamic initialItem;
  const SaleFormScreen({super.key, this.initialItem});

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String _itemType = 'Fish';
  dynamic _selectedItem;
  final _buyerController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _notesController = TextEditingController();
  DateTime _saleDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.initialItem != null) {
      if (widget.initialItem is BreederFish) {
        _itemType = 'Fish';
        _selectedItem = widget.initialItem;
      } else if (widget.initialItem is FryBatch) {
        _itemType = 'Fry';
        _selectedItem = widget.initialItem;
      }
    }
  }

  @override
  void dispose() {
    _buyerController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _saleDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accentCyan,
              onPrimary: Colors.white,
              surface: AppTheme.cardDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _saleDate = picked);
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate() || _selectedItem == null) {
      if (_selectedItem == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an item to sell')),
        );
      }
      return;
    }

    final sale = SaleRecord(
      id: const Uuid().v4(),
      itemType: _itemType,
      itemId: _itemType == 'Fish' ? (_selectedItem as BreederFish).id! : (_selectedItem as FryBatch).id!,
      itemName: _itemType == 'Fish' ? (_selectedItem as BreederFish).name : 'Fry Batch (${(_selectedItem as FryBatch).birthDate})',
      saleDate: _saleDate,
      buyerName: _buyerController.text.isEmpty ? null : _buyerController.text,
      price: double.parse(_priceController.text),
      quantity: int.parse(_quantityController.text),
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      createdAt: DateTime.now(),
    );

    // Save sale
    await context.read<SalesProvider>().addSale(sale);

    // If fish, update status to 'Sold'
    if (_itemType == 'Fish') {
      final updatedFish = (_selectedItem as BreederFish).copyWith(status: 'Sold');
      await context.read<FishProvider>().updateFish(updatedFish);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record New Sale'),
        backgroundColor: AppTheme.cardDark,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildItemTypeToggle(),
            const SizedBox(height: 16),
            _buildItemPicker(),
            const SizedBox(height: 16),
            _buildPriceAndQuantity(),
            const SizedBox(height: 16),
            _buildBuyerAndDate(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: AppTheme.inputDecoration('Notes').copyWith(prefixIcon: const Icon(Icons.note)),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              style: AppTheme.primaryButtonStyle,
              child: const Text('Save Sale Record'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemTypeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _itemType = 'Fish';
                _selectedItem = null;
                _quantityController.text = '1';
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _itemType == 'Fish' ? AppTheme.accentCyan : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    'Breeder Fish',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _itemType == 'Fish' ? Colors.white : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _itemType = 'Fry';
                _selectedItem = null;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _itemType == 'Fry' ? AppTheme.accentCyan : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    'Fry Batch',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _itemType == 'Fry' ? Colors.white : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemPicker() {
    if (_itemType == 'Fish') {
      return Consumer<FishProvider>(
        builder: (context, provider, child) {
          final activeFishes = provider.fishes.where((f) => f.status == 'Active').toList();
          return DropdownButtonFormField<BreederFish>(
            dropdownColor: AppTheme.cardDark,
            decoration: AppTheme.inputDecoration('Select Fish').copyWith(prefixIcon: const Icon(Icons.set_meal)),
            value: _selectedItem is BreederFish ? _selectedItem : null,
            items: activeFishes.map((fish) {
              return DropdownMenuItem(
                value: fish,
                child: Text('${fish.name} (${fish.strainName ?? 'No Strain'})'),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedItem = val),
          );
        },
      );
    } else {
      return Consumer<FryProvider>(
        builder: (context, provider, child) {
          return DropdownButtonFormField<FryBatch>(
            dropdownColor: AppTheme.cardDark,
            decoration: AppTheme.inputDecoration('Select Fry Batch').copyWith(prefixIcon: const Icon(Icons.child_care)),
            value: _selectedItem is FryBatch ? _selectedItem : null,
            items: provider.batches.map((batch) {
              return DropdownMenuItem(
                value: batch,
                child: Text('Batch: ${DateFormat('MMM dd').format(batch.birthDate)} (${batch.strainName ?? 'No Strain'})'),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedItem = val),
          );
        },
      );
    }
  }

  Widget _buildPriceAndQuantity() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: AppTheme.inputDecoration('Price per unit').copyWith(
              prefixIcon: Consumer<ConfigProvider>(
                builder: (context, config, _) => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    config.currencySymbol,
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: TextFormField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            enabled: _itemType == 'Fry',
            decoration: AppTheme.inputDecoration('Qty'),
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildBuyerAndDate() {
    return Column(
      children: [
        TextFormField(
          controller: _buyerController,
          decoration: AppTheme.inputDecoration('Buyer Name').copyWith(prefixIcon: const Icon(Icons.person)),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 20, color: AppTheme.accentCyan),
                const SizedBox(width: 12),
                Text(
                  'Sale Date: ${DateFormat('MMM dd, yyyy').format(_saleDate)}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
