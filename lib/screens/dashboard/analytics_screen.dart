import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/fry_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/strain_provider.dart';
import '../../theme/app_theme.dart';
import '../../models/fry_batch.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Analytics'),
      ),
      body: Consumer3<FryProvider, BreedingProvider, StrainProvider>(
        builder: (context, fryProv, breedingProv, strainProv, _) {
          if (fryProv.batches.isEmpty) {
            return const Center(
              child: Text('No data available for analytics yet.', style: TextStyle(color: AppTheme.textMuted)),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Fry Survival Rates (%)'),
                const SizedBox(height: 16),
                _buildSurvivalChart(fryProv.batches),
                const SizedBox(height: 32),
                _sectionHeader('Best Performing Pairs'),
                const SizedBox(height: 16),
                _buildBestPairsList(breedingProv.pairs, fryProv.batches),
                const SizedBox(height: 32),
                _sectionHeader('Strain Productivity'),
                const SizedBox(height: 16),
                _buildStrainStats(strainProv.strains, fryProv.batches),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.accentCyan)),
      ],
    );
  }

  Widget _buildSurvivalChart(List<FryBatch> batches) {
    // Show last 10 batches for clarity
    final recentBatches = batches.length > 10 ? batches.sublist(batches.length - 10) : batches;
    
    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      decoration: AppTheme.cardDecoration,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toStringAsFixed(1)}%',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < recentBatches.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        DateFormat('MM/dd').format(recentBatches[index].birthDate),
                        style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 35),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(recentBatches.length, (i) {
            final batch = recentBatches[i];
            final rate = batch.initialCount > 0 ? (batch.count / batch.initialCount) * 100 : 0.0;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: rate.toDouble(),
                  gradient: AppTheme.primaryGradient,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBestPairsList(List<dynamic> pairs, List<FryBatch> batches) {
    // Calculate total fry per pair
    Map<String, int> pairFryCount = {};
    for (var batch in batches) {
      if (batch.breedingPairId != null) {
        pairFryCount[batch.breedingPairId!] = (pairFryCount[batch.breedingPairId!] ?? 0) + batch.initialCount;
      }
    }

    // Sort pairs by count
    var sortedPairIds = pairFryCount.keys.toList()
      ..sort((a, b) => pairFryCount[b]!.compareTo(pairFryCount[a]!));

    return Column(
      children: sortedPairIds.take(5).map((pairId) {
        final pairMatch = pairs.where((p) => p.id == pairId);
        final pair = pairMatch.isNotEmpty ? pairMatch.first : null;
        if (pair == null) return const SizedBox.shrink();
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: AppTheme.cardDecoration,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.accentCyan.withOpacity(0.1),
              child: const Icon(Icons.favorite, color: AppTheme.accentCyan),
            ),
            title: Text('Pair ID: ${pairId.substring(0, 8)}...'),
            subtitle: Text('Total Fry Produced: ${pairFryCount[pairId]}'),
            trailing: const Icon(Icons.trending_up, color: AppTheme.forestGreen),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStrainStats(List<dynamic> strains, List<FryBatch> batches) {
    Map<String, List<double>> strainRates = {};
    for (var batch in batches) {
      if (batch.strainId != null) {
        final rate = batch.initialCount > 0 ? (batch.count / batch.initialCount) : 0.0;
        strainRates.putIfAbsent(batch.strainId!, () => []).add(rate);
      }
    }

    return Column(
      children: strainRates.entries.map((entry) {
        final strainMatch = strains.where((s) => s.id == entry.key);
        final strain = strainMatch.isNotEmpty ? strainMatch.first : null;
        if (strain == null) return const SizedBox.shrink();

        final avgRate = (entry.value.reduce((a, b) => a + b) / entry.value.length) * 100;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: AppTheme.cardDecoration,
          child: ListTile(
            title: Text(strain.name),
            subtitle: Text('Avg Survival: ${avgRate.toStringAsFixed(1)}%'),
            trailing: SizedBox(
              width: 100,
              child: LinearProgressIndicator(
                value: avgRate / 100,
                backgroundColor: Colors.white10,
                color: avgRate > 70 ? AppTheme.forestGreen : AppTheme.warningAmber,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
