import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';
import 'add_inventory_dialog.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key});

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  String _filterType = 'All';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<InventoryProvider>().loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: Consumer<InventoryProvider>(
              builder: (context, provider, _) {
                var items = provider.items;
                if (_filterType != 'All') {
                  items = items.where((i) => i.type == _filterType).toList();
                }

                if (items.isEmpty) {
                  return const Center(
                    child: Text('No inventory items found', style: TextStyle(color: AppTheme.textMuted)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final ratio = item.totalQuantity > 0 
                      ? (item.currentQuantity / item.totalQuantity).clamp(0.0, 1.0)
                      : 0.0;
                    
                    Color progressColor = AppTheme.successGreen;
                    if (ratio < 0.10) {
                      progressColor = AppTheme.errorRed;
                    } else if (ratio < 0.30) {
                      progressColor = AppTheme.warningAmber;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: AppTheme.cardDecoration,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.surfaceDark,
                          child: Icon(
                            item.type == 'Food' ? Icons.set_meal :
                            item.type == 'Medication' ? Icons.medical_services : Icons.construction,
                            color: progressColor,
                          ),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(item.itemName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              '\${item.currentQuantity.toStringAsFixed(1)} / \${item.totalQuantity.toStringAsFixed(1)} \${item.unit}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: ratio,
                                backgroundColor: Colors.white12,
                                color: progressColor,
                                minHeight: 8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (item.dailyConsumptionRate > 0)
                              Text(
                                "Est. ${(item.currentQuantity / item.dailyConsumptionRate).toStringAsFixed(0)} days left (-${item.dailyConsumptionRate}${item.unit}/day)",
                                style: const TextStyle(fontSize: 11, color: AppTheme.accentCyan),
                              ),
                            const SizedBox(height: 4),
                            Text("Updated: ${DateFormat('MMM dd, yyyy').format(item.lastUpdated)}", style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                          ],
                        ),
                        onTap: () => _showEditDialog(context, item),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: ['All', 'Food', 'Medication', 'Equipment'].map((type) {
          final isSelected = _filterType == type;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() => _filterType = type);
              },
              selectedColor: AppTheme.accentCyan.withOpacity(0.3),
              checkmarkColor: AppTheme.accentCyan,
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddInventoryDialog(),
    ).then((_) => _checkLowStockAndAlert(context));
  }

  void _showEditDialog(BuildContext context, dynamic item) {
    showDialog(
      context: context,
      builder: (context) => AddInventoryDialog(item: item),
    ).then((_) => _checkLowStockAndAlert(context));
  }

  Future<void> _checkLowStockAndAlert(BuildContext context) async {
    final invProv = context.read<InventoryProvider>();
    final taskProv = context.read<TaskProvider>();
    
    for (var item in invProv.items) {
      final reminder = await invProv.checkLowStock(item);
      if (reminder != null) {
        // Only add if another identical task doesn't already exist
        final exists = taskProv.tasks.any((t) => t.title == reminder.title && t.isCompleted == false);
        if (!exists) {
           await taskProv.addTask(reminder);
           if (context.mounted) {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text('Low Stock Alert: Task created for ${item.itemName}')),
             );
           }
        }
      }
    }
  }
}
