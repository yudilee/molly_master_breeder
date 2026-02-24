import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/strain_provider.dart';
import '../../providers/fish_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/water_log_provider.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Pre-load data to ensure counts are accurate immediately upon opening the app
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StrainProvider>().loadStrains();
      context.read<FishProvider>().loadFishes();
      context.read<BreedingProvider>().loadPairs();
      context.read<FryProvider>().loadBatches();
      context.read<SalesProvider>().fetchSales();
      context.read<WaterLogProvider>().fetchLogs();
    });
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Breeding Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Consumer4<StrainProvider, FishProvider, BreedingProvider, FryProvider>(
                    builder: (context, strainProv, fishProv, breedProv, fryProv, _) {
                      return GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.0,
                        children: [
                          _buildStatCard(
                            context,
                            title: 'Master Strains',
                            value: '${strainProv.strains.length}',
                            icon: Icons.pets,
                            color: AppTheme.accentCyan,
                          ),
                          _buildStatCard(
                            context,
                            title: 'Total Fishes',
                            value: '${fishProv.fishes.length}',
                            icon: Icons.set_meal,
                            color: Colors.blueAccent,
                          ),
                          _buildStatCard(
                            context,
                            title: 'Active Pairs',
                            value: '${breedProv.pairs.length}',
                            icon: Icons.favorite,
                            color: Colors.pinkAccent,
                          ),
                          _buildStatCard(
                            context,
                            title: 'Fry Batches',
                            value: '${fryProv.batches.length}',
                            icon: Icons.child_care,
                            color: AppTheme.warningAmber,
                          ),
                          Consumer<SalesProvider>(
                            builder: (context, salesProv, _) {
                              return _buildStatCard(
                                context,
                                title: 'Total Revenue',
                                value: '\$${salesProv.totalRevenue.toStringAsFixed(0)}',
                                icon: Icons.monetization_on,
                                color: AppTheme.forestGreen,
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Latest Water Quality',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Consumer<WaterLogProvider>(
                    builder: (context, provider, _) {
                      final latest = provider.latestLog;
                      if (latest == null) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: AppTheme.cardDecoration,
                          child: const Center(
                            child: Text(
                              'No logs recorded yet',
                              style: TextStyle(color: AppTheme.textMuted),
                            ),
                          ),
                        );
                      }

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AppTheme.cardDecoration,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('EEEE, MMM dd').format(latest.date),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.accentCyan,
                                  ),
                                ),
                                const Icon(Icons.opacity, color: AppTheme.accentCyan, size: 20),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                if (latest.ph != null) _buildMiniStat('pH', latest.ph!.toStringAsFixed(1)),
                                if (latest.temperature != null) _buildMiniStat('Temp', '${latest.temperature!.toStringAsFixed(0)}°C'),
                                if (latest.ammonia != null) _buildMiniStat('NH3', latest.ammonia!.toStringAsFixed(2)),
                                if (latest.nitrate != null) _buildMiniStat('NO3', latest.nitrate!.toStringAsFixed(1)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
