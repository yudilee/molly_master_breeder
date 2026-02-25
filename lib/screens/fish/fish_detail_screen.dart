import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/breeder_fish.dart';
import '../../models/mortality_log.dart';
import '../../providers/fish_provider.dart';
import '../../providers/strain_provider.dart';
import '../../providers/tank_provider.dart';
import '../../providers/treatment_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/add_treatment_sheet.dart';
import 'fish_pedigree_screen.dart';
import 'fish_form_screen.dart';
import 'mortality_log_dialog.dart';

class FishDetailScreen extends StatefulWidget {
  final BreederFish fish;

  const FishDetailScreen({super.key, required this.fish});

  @override
  State<FishDetailScreen> createState() => _FishDetailScreenState();
}

class _FishDetailScreenState extends State<FishDetailScreen> {
  @override
  Widget build(BuildContext context) {
    // Refresh the fish object from the provider to get the latest quantity
    final allFishes = context.watch<FishProvider>().fishes;
    final fishId = widget.fish.id;
    final currentFish = allFishes.firstWhere(
      (f) => f.id == fishId,
      orElse: () => widget.fish,
    );

    final strainName = context.read<StrainProvider>().strains
        .where((s) => s.id == currentFish.strainId)
        .map((s) => s.name)
        .firstOrNull ?? 'Unknown Strain';

    final tankName = context.read<TankProvider>().tanks
        .where((t) => t.id == currentFish.tankId)
        .map((t) => t.name)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentFish.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FishFormScreen(fish: currentFish),
                ),
              );
            },
          ),
          if (!currentFish.isBulk)
            IconButton(
              icon: const Icon(Icons.account_tree),
              tooltip: 'View Pedigree',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FishPedigreeScreen(fish: currentFish),
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (currentFish.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(currentFish.imagePath!),
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            _buildInfoCard(currentFish, strainName, tankName),
            const SizedBox(height: 24),
            
            if (currentFish.isBulk)
              _buildBulkActionsCard(context, currentFish),
              
            if (currentFish.isBulk)
               _buildMortalityHistory(context, currentFish),
               
            const SizedBox(height: 12),
            _buildTreatmentHistory(context, currentFish),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BreederFish fish, String strainName, String? tankName) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                fish.isBulk ? 'Bulk Group: ${fish.name}' : fish.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.accentCyan),
              ),
              if (fish.isBulk)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.warningAmber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Qty: ${fish.quantity}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.warningAmber),
                  ),
                ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow('Strain', strainName),
          _buildInfoRow('Gender', fish.gender),
          if (fish.birthDate != null)
            _buildInfoRow('Birth Date', DateFormat('MMM dd, yyyy').format(fish.birthDate!)),
          _buildInfoRow('Origin', fish.origin),
          _buildInfoRow('Status', fish.status),
          if (tankName != null)
            _buildInfoRow('Tank', tankName),
            
          if (fish.physicalCharacteristics != null && fish.physicalCharacteristics!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Characteristics:', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 4),
            Text(fish.physicalCharacteristics!),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildBulkActionsCard(BuildContext context, BreederFish fish) {
    return Card(
      color: AppTheme.cardDark,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Bulk Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: fish.quantity > 0 ? () => _showMortalityDialog(context, fish) : null,
              icon: const Icon(Icons.dangerous),
              label: const Text('Log Mortality'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed.withOpacity(0.8),
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: fish.quantity > 0 ? () => _extractIndividual(context, fish) : null,
              icon: const Icon(Icons.search),
              label: const Text('Select Individual for Breeding'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showMortalityDialog(BuildContext context, BreederFish fish) {
    showDialog(
      context: context,
      builder: (ctx) => MortalityLogDialog(fish: fish),
    );
  }

  void _extractIndividual(BuildContext context, BreederFish bulkFish) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FishFormScreen(
          fish: null,
          initialBulkSource: bulkFish,
        ),
      ),
    );
  }
  
  Widget _buildMortalityHistory(BuildContext context, BreederFish fish) {
    return FutureBuilder<List<MortalityLog>>(
      future: context.read<FishProvider>().loadMortalityLogs(fish.id!),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        
        final logs = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const Text('Mortality History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...logs.map((log) => Card(
              color: AppTheme.surfaceDark,
              child: ListTile(
                leading: const Icon(Icons.warning, color: AppTheme.warningAmber),
                title: Text('${log.quantity} fish died'),
                subtitle: Text(DateFormat('MMM dd, yyyy').format(log.date)),
                trailing: log.reason != null && log.reason!.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.info_outline),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Reason: ${log.reason}')),
                          );
                        },
                      )
                    : null,
              ),
            )),
          ],
        );
      },
    );
  }

  Widget _buildTreatmentHistory(BuildContext context, BreederFish fish) {
    return Consumer<TreatmentProvider>(
      builder: (context, provider, _) {
        final logs = provider.getTreatmentsByFish(fish.id!);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Treatment History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => AddTreatmentSheet(
                        initialFishId: fish.id!,
                        initialTankId: fish.tankId,
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline, color: AppTheme.warningAmber),
                  label: const Text('Add', style: TextStyle(color: AppTheme.warningAmber)),
                ),
              ],
            ),
            if (logs.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text('No treatments recorded for this fish.', style: TextStyle(color: AppTheme.textMuted)),
              )
            else
              ...logs.map((log) {
                final isCompleted = log.status == 'Completed';
                return Card(
                  color: AppTheme.surfaceDark,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      isCompleted ? Icons.check_circle : Icons.healing,
                      color: isCompleted ? AppTheme.forestGreen : AppTheme.warningAmber,
                    ),
                    title: Text(log.diseaseName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${log.medication} (${log.dosage})'),
                        Text(
                          'Started: ${DateFormat('MMM dd').format(log.startDate)}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                    trailing: Text(
                      log.status,
                      style: TextStyle(
                        color: isCompleted ? AppTheme.forestGreen : AppTheme.warningAmber,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
