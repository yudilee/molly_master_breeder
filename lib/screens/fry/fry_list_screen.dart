import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/fry_provider.dart';
import '../../models/fry_batch.dart';
import '../../theme/app_theme.dart';
import 'fry_form_screen.dart';
import 'fry_detail_screen.dart';

class FryListScreen extends StatefulWidget {
  const FryListScreen({super.key});

  @override
  State<FryListScreen> createState() => _FryListScreenState();
}

class _FryListScreenState extends State<FryListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FryProvider>().loadBatches();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<FryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accentCyan),
            );
          }

          if (provider.batches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.child_care,
                      size: 64,
                      color: AppTheme.accentCyan.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Fry Batches Yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to log your first fry batch',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.batches.length,
            itemBuilder: (context, index) {
              final batch = provider.batches[index];
              return _FryBatchCard(batch: batch);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FryFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Batch'),
      ),
    );
  }
}

class _FryBatchCard extends StatelessWidget {
  final FryBatch batch;

  const _FryBatchCard({required this.batch});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FryDetailScreen(batch: batch),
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
              child: batch.imagePath != null && batch.imagePath!.isNotEmpty
                  ? Image.file(
                      File(batch.imagePath!),
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppTheme.accentCyan.withOpacity(0.1),
                      child: Icon(
                        Icons.child_care,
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
                    // Parent names
                    if (batch.maleName != null || batch.femaleName != null)
                      Text(
                        '${batch.maleName ?? "?"} × ${batch.femaleName ?? "?"}',
                        style: Theme.of(context).textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (batch.strainName != null &&
                        batch.strainName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        batch.strainName!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.forestGreen,
                            ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 13, color: AppTheme.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          dateFormat.format(batch.birthDate),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.accentCyan.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${batch.initialCount} fry',
                            style: const TextStyle(
                              color: AppTheme.accentCyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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
}
