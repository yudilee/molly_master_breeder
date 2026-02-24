import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/strain_provider.dart';
import '../../models/strain.dart';
import '../../theme/app_theme.dart';
import 'strain_form_screen.dart';
import 'strain_detail_screen.dart';

class StrainListScreen extends StatefulWidget {
  const StrainListScreen({super.key});

  @override
  State<StrainListScreen> createState() => _StrainListScreenState();
}

class _StrainListScreenState extends State<StrainListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StrainProvider>().loadStrains();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<StrainProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accentCyan),
            );
          }

          if (provider.strains.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.deepWaterBlue.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.pets,
                      size: 64,
                      color: AppTheme.accentCyan.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Strains Yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add your first fish strain',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.strains.length,
            itemBuilder: (context, index) {
              final strain = provider.strains[index];
              return _StrainCard(strain: strain);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_strain_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StrainFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _StrainCard extends StatelessWidget {
  final Strain strain;

  const _StrainCard({required this.strain});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StrainDetailScreen(strain: strain),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: AppTheme.cardDecoration,
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            // Thumbnail
            SizedBox(
              width: 100,
              height: 100,
              child: strain.imagePath != null && strain.imagePath!.isNotEmpty
                  ? Image.file(
                      File(strain.imagePath!),
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppTheme.deepWaterBlue.withOpacity(0.2),
                      child: Icon(
                        Icons.pets,
                        size: 36,
                        color: AppTheme.accentCyan.withOpacity(0.5),
                      ),
                    ),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strain.name,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: _parseColor(strain.visualColor),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white24,
                              width: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            strain.visualColor,
                            style: Theme.of(context).textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (strain.tailFinTraits.isNotEmpty)
                      Chip(
                        label: Text(
                          strain.tailFinTraits,
                          style: const TextStyle(fontSize: 10),
                        ),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.chevron_right,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String colorName) {
    final lower = colorName.toLowerCase();
    if (lower.contains('red')) return Colors.red;
    if (lower.contains('blue')) return Colors.blue;
    if (lower.contains('green')) return Colors.green;
    if (lower.contains('yellow')) return Colors.yellow;
    if (lower.contains('orange')) return Colors.orange;
    if (lower.contains('purple')) return Colors.purple;
    if (lower.contains('black')) return Colors.black;
    if (lower.contains('white')) return Colors.white;
    if (lower.contains('gold')) return Colors.amber;
    if (lower.contains('silver')) return Colors.grey;
    if (lower.contains('pink')) return Colors.pink;
    return AppTheme.accentCyan;
  }
}
