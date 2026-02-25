import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../providers/water_log_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/config_provider.dart';
import '../../models/water_log.dart';
import '../../widgets/add_water_log_sheet.dart';

class WaterLogScreen extends StatefulWidget {
  const WaterLogScreen({super.key});

  @override
  State<WaterLogScreen> createState() => _WaterLogScreenState();
}

class _WaterLogScreenState extends State<WaterLogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WaterLogProvider>().fetchLogs();
    });
  }

  void _showAddLogSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddWaterLogSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<WaterLogProvider>(
        builder: (context, provider, child) {
          if (provider.logs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.opacity, size: 80, color: AppTheme.textMuted.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text(
                    'No water logs yet',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.logs.length,
            itemBuilder: (context, index) {
              final log = provider.logs[index];
              return _buildLogCard(log);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_water_log_fab',
        backgroundColor: AppTheme.accentCyan,
        onPressed: _showAddLogSheet,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLogCard(WaterLog log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('EEE, MMM dd, yyyy • HH:mm').format(log.date),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentCyan),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppTheme.errorRed, size: 20),
                onPressed: () => context.read<WaterLogProvider>().deleteLog(log.id),
              ),
            ],
          ),
          if (log.tankType != 'General' && log.tankId != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  log.tankType == 'BreedingPair' ? Icons.favorite : Icons.child_care,
                  size: 14,
                  color: AppTheme.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  'Tank: ${log.tankType == "BreedingPair" ? "Breeding Pair" : "Fry Batch"}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ],
          const Divider(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              if (log.ph != null) _buildParam('pH', log.ph!.toStringAsFixed(1), Icons.science),
              if (log.temperature != null)
                Consumer<ConfigProvider>(
                  builder: (context, config, _) {
                    final temp = config.convertTemp(log.temperature!);
                    return _buildParam(
                      'Temp',
                      '${temp.toStringAsFixed(1)}°${config.tempUnit == 'Celsius' ? 'C' : 'F'}',
                      Icons.thermostat,
                    );
                  },
                ),
              if (log.ammonia != null) _buildParam('Ammonia', '${log.ammonia!.toStringAsFixed(2)} ppm', Icons.warning_amber),
              if (log.nitrite != null) _buildParam('Nitrite', '${log.nitrite!.toStringAsFixed(2)} ppm', Icons.warning_amber),
              if (log.nitrate != null) _buildParam('Nitrate', '${log.nitrate!.toStringAsFixed(1)} ppm', Icons.warning_amber),
            ],
          ),
          if (log.notes != null && log.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              log.notes!,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildParam(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppTheme.textMuted),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}
