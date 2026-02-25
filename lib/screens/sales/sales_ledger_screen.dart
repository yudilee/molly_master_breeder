import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/sales_provider.dart';
import '../../providers/config_provider.dart';
import '../../models/sale_record.dart';
import 'sale_form_screen.dart';

class SalesLedgerScreen extends StatefulWidget {
  const SalesLedgerScreen({super.key});

  @override
  State<SalesLedgerScreen> createState() => _SalesLedgerScreenState();
}

class _SalesLedgerScreenState extends State<SalesLedgerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalesProvider>().fetchSales();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<SalesProvider>(
        builder: (context, provider, child) {
          if (provider.sales.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.point_of_sale, size: 80, color: AppTheme.textMuted.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text(
                    'No sales recorded yet',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              _buildSummaryHeader(context, provider.totalRevenue),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.sales.length,
                  itemBuilder: (context, index) {
                    final sale = provider.sales[index];
                    return _buildSaleCard(sale);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_sale_fab',
        backgroundColor: AppTheme.accentCyan,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SaleFormScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSummaryHeader(BuildContext context, double total) {
    final symbol = context.watch<ConfigProvider>().currencySymbol;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Total Revenue',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            '$symbol${total.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppTheme.accentCyan,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleCard(SaleRecord sale) {
    final symbol = context.watch<ConfigProvider>().currencySymbol;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppTheme.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: sale.itemType == 'Fish' ? Colors.blue.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
          child: Icon(
            sale.itemType == 'Fish' ? Icons.set_meal : Icons.child_care,
            color: sale.itemType == 'Fish' ? Colors.blue : Colors.orange,
          ),
        ),
        title: Text(
          sale.itemName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${sale.quantity} x $symbol${sale.price.toStringAsFixed(2)}'),
            Text(
              DateFormat('MMM dd, yyyy').format(sale.saleDate),
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
        trailing: Text(
          '$symbol${(sale.price * sale.quantity).toStringAsFixed(2)}',
          style: const TextStyle(
            color: AppTheme.accentCyan,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
