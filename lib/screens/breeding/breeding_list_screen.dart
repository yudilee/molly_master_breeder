import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/breeding_provider.dart';
import '../../models/breeding_pair.dart';
import '../../theme/app_theme.dart';
import 'breeding_form_screen.dart';
import 'breeding_detail_screen.dart';

class BreedingListScreen extends StatefulWidget {
  const BreedingListScreen({super.key});

  @override
  State<BreedingListScreen> createState() => _BreedingListScreenState();
}

class _BreedingListScreenState extends State<BreedingListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BreedingProvider>().loadPairs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<BreedingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accentCyan),
            );
          }

          if (provider.pairs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.forestGreen.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite,
                      size: 64,
                      color: AppTheme.forestGreen.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Breeding Pairs Yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to pair your first breeders',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.pairs.length,
            itemBuilder: (context, index) {
              final pair = provider.pairs[index];
              return _BreedingCard(pair: pair);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_breeding_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BreedingFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Pair'),
      ),
    );
  }
}

class _BreedingCard extends StatelessWidget {
  final BreedingPair pair;

  const _BreedingCard({required this.pair});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BreedingDetailScreen(pair: pair),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: AppTheme.cardDecoration,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // ── Photo banner ──
            if (pair.imagePath != null && pair.imagePath!.isNotEmpty)
              SizedBox(
                height: 140,
                width: double.infinity,
                child: Image.file(
                  File(pair.imagePath!),
                  fit: BoxFit.cover,
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Male Header ──
                  if (pair.maleFish != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('♂ ', style: TextStyle(color: Colors.lightBlueAccent, fontSize: 16)),
                          Text(
                            '${pair.maleFish!.name}${pair.maleFish!.strainName != null ? ' (${pair.maleFish!.strainName})' : ''}',
                            style: const TextStyle(
                              color: Colors.lightBlueAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  const Padding(
                    padding: EdgeInsets.only(left: 12, bottom: 8),
                    child: Icon(Icons.close, size: 16, color: AppTheme.textMuted),
                  ),

                  // ── Female(s) Header ──
                  if (pair.femaleFishes != null && pair.femaleFishes!.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: pair.femaleFishes!.map((f) => 
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.pink.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.pink.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('♀ ', style: TextStyle(color: Colors.pinkAccent, fontSize: 16)),
                              Text(
                                '${f.name}${f.strainName != null ? ' (${f.strainName})' : ''}',
                                style: const TextStyle(
                                  color: Colors.pinkAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      ).toList(),
                    ),
                  
                  const SizedBox(height: 16),

                  // ── Strain / Date ──
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (pair.strainName != null && pair.strainName!.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.pets, size: 14, color: AppTheme.forestGreen),
                          label: Text(pair.strainName!),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      if (pair.startDate != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              dateFormat.format(pair.startDate!),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
