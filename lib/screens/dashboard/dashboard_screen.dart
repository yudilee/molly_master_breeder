import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/strain_provider.dart';
import '../../providers/fish_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/water_log_provider.dart';
import '../../providers/config_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/tank_provider.dart';
import '../../theme/app_theme.dart';
import '../breeding/breeding_detail_screen.dart';
import '../fry/fry_detail_screen.dart';
import '../inventory/inventory_list_screen.dart';
import 'analytics_screen.dart';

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
      context.read<InventoryProvider>().loadItems();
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

  Widget _buildAnalyticsCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentCyan.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.analytics, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 20),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'View Advanced Analytics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Track survival rates & productivity',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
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
                  const SizedBox(height: 24),
                  _sectionHeader(context, 'Advanced Insights'),
                  const SizedBox(height: 16),
                  _buildAnalyticsCard(context),
                  const SizedBox(height: 24),
                  _sectionHeader(context, 'Recent Breeding Activity'),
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
                          Consumer<TankProvider>(
                            builder: (context, tankProv, _) {
                              return _buildStatCard(
                                context,
                                title: 'Total Tanks',
                                value: '${tankProv.tanks.length}',
                                icon: Icons.water_drop,
                                color: Colors.teal,
                              );
                            },
                          ),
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
                            value: '${fishProv.totalActiveFishes}',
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
                            title: 'Total Fry',
                            value: '${fryProv.totalActiveFry}',
                            icon: Icons.child_care,
                            color: AppTheme.warningAmber,
                          ),
                          Consumer2<SalesProvider, ConfigProvider>(
                            builder: (context, salesProv, config, _) {
                              return _buildStatCard(
                                context,
                                title: 'Total Revenue',
                                value: '${config.currencySymbol}${salesProv.totalRevenue.toStringAsFixed(0)}',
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
                                if (latest.temperature != null)
                                  Consumer<ConfigProvider>(
                                    builder: (context, config, _) {
                                      final temp = config.convertTemp(latest.temperature!);
                                      return _buildMiniStat(
                                        'Temp',
                                        '${temp.toStringAsFixed(0)}°${config.tempUnit == 'Celsius' ? 'C' : 'F'}',
                                      );
                                    },
                                  ),
                                if (latest.ammonia != null) _buildMiniStat('NH3', latest.ammonia!.toStringAsFixed(2)),
                                if (latest.nitrate != null) _buildMiniStat('NO3', latest.nitrate!.toStringAsFixed(1)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Inventory Status',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const InventoryListScreen()),
                        ),
                        child: const Text('Manage', style: TextStyle(color: AppTheme.accentCyan)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Consumer<InventoryProvider>(
                    builder: (context, provider, _) {
                      final items = provider.items;
                      if (items.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: AppTheme.cardDecoration,
                          child: const Center(
                            child: Text('No inventory items tracked', style: TextStyle(color: AppTheme.textMuted)),
                          ),
                        );
                      }

                      final lowStockItems = items.where((item) {
                        final ratio = item.totalQuantity > 0 ? item.currentQuantity / item.totalQuantity : 0;
                        final daysLeft = item.dailyConsumptionRate > 0 ? item.currentQuantity / item.dailyConsumptionRate : 999;
                        return ratio < 0.20 || daysLeft < 7;
                      }).toList();

                      if (lowStockItems.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: AppTheme.cardDecoration,
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle, color: AppTheme.successGreen),
                              SizedBox(width: 12),
                              Text('All inventory levels are good.', style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: lowStockItems.map((item) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.errorRed.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.warning_amber_rounded, color: AppTheme.errorRed),
                              title: Text('Low Stock: \${item.itemName}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                              subtitle: Text(
                                '\${item.currentQuantity.toStringAsFixed(1)} \${item.unit} remaining',
                                style: const TextStyle(color: AppTheme.errorRed),
                              ),
                            ),
                          );
                        }).toList(),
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
