import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/breeding_pair.dart';
import '../../models/water_log.dart';
import '../../providers/water_log_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/config_provider.dart';
import '../../widgets/add_water_log_sheet.dart';
import '../../theme/app_theme.dart';
import 'breeding_form_screen.dart';
import '../../providers/tank_provider.dart';
import '../tank/tank_detail_screen.dart';

class BreedingDetailScreen extends StatefulWidget {
  final BreedingPair pair;

  const BreedingDetailScreen({super.key, required this.pair});

  @override
  State<BreedingDetailScreen> createState() => _BreedingDetailScreenState();
}

class _BreedingDetailScreenState extends State<BreedingDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pair Details'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Overview', icon: Icon(Icons.info_outline)),
              Tab(text: 'Water Quality', icon: Icon(Icons.opacity)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BreedingFormScreen(pair: widget.pair),
                  ),
                );
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // ── Overview Tab ──
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPairHeader(context, dateFormat),
                  const SizedBox(height: 24),
                  _buildTankOverview(context, widget.pair.tankId),
                  if (widget.pair.tankId != null) const SizedBox(height: 24),
                  _buildFishDetails(context),
                ],
              ),
            ),
            // ── Water Quality Tab ──
            _WaterQualityTab(pairId: widget.pair.id!),
          ],
        ),
      ),
    );
  }

  Widget _buildPairHeader(BuildContext context, DateFormat dateFormat) {
    return Container(
      decoration: AppTheme.cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (widget.pair.imagePath != null && widget.pair.imagePath!.isNotEmpty)
            SizedBox(
              height: 200,
              width: double.infinity,
              child: Image.file(
                File(widget.pair.imagePath!),
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.pair.strainName ?? 'Unnamed Strain',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.accentCyan,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (widget.pair.startDate != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.forestGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Started: ${dateFormat.format(widget.pair.startDate!)}',
                          style: const TextStyle(
                            color: AppTheme.forestGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFishDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Breeding Stock', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (widget.pair.maleFish != null)
          _buildFishTile(context, widget.pair.maleFish!, 'Male (Sire)', Colors.blue),
        const SizedBox(height: 12),
        if (widget.pair.femaleFishes != null)
          ...widget.pair.femaleFishes!.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildFishTile(context, f, 'Female (Dam)', Colors.pink),
              )),
      ],
    );
  }

  Widget _buildTankOverview(BuildContext context, String? tankId) {
    if (tankId == null) return const SizedBox.shrink();

    return Consumer<TankProvider>(
      builder: (context, tankProv, _) {
        final tankIndex = tankProv.tanks.indexWhere((t) => t.id == tankId);
        if (tankIndex == -1) return const SizedBox.shrink();
        final tank = tankProv.tanks[tankIndex];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tank Assignment', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Container(
              decoration: AppTheme.cardDecoration,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.inventory_2, color: AppTheme.accentCyan),
                ),
                title: Text(tank.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                subtitle: Text('Type: ${tank.type}${tank.capacity != null ? '\nCapacity: ${tank.capacity}L' : ''}', style: const TextStyle(color: AppTheme.textMuted, height: 1.4)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.textMuted),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TankDetailScreen(tank: tank),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFishTile(BuildContext context, dynamic fish, String role, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              role.contains('Male') ? Icons.male : Icons.female,
              color: color,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fish.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(role, style: TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterQualityTab extends StatelessWidget {
  final String pairId;

  const _WaterQualityTab({required this.pairId});

  void _showAddLog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddWaterLogSheet(
        initialTankId: pairId,
        initialTankType: 'BreedingPair',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Water History',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddLog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Log'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentCyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Consumer<WaterLogProvider>(
            builder: (context, provider, _) {
              final logs = provider.getTankLogs(pairId, 'BreedingPair');

              if (logs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.science_outlined, size: 48, color: AppTheme.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      const Text('No water logs for this pair', style: TextStyle(color: AppTheme.textMuted)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];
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
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.errorRed),
                              onPressed: () => provider.deleteLog(log.id),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          children: [
                            if (log.ph != null) _buildParam('pH', log.ph!.toStringAsFixed(1)),
                            if (log.temperature != null)
                              Consumer<ConfigProvider>(
                                builder: (context, config, _) {
                                  final temp = config.convertTemp(log.temperature!);
                                  return _buildParam(
                                    'Temp',
                                    '${temp.toStringAsFixed(1)}°${config.tempUnit == 'Celsius' ? 'C' : 'F'}',
                                  );
                                },
                              ),
                            if (log.ammonia != null) _buildParam('NH3', '${log.ammonia!.toStringAsFixed(2)}'),
                            if (log.nitrite != null) _buildParam('NO2', '${log.nitrite!.toStringAsFixed(2)}'),
                            if (log.nitrate != null) _buildParam('NO3', '${log.nitrate!.toStringAsFixed(1)}'),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildParam(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}
