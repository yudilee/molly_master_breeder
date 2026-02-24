import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/fry_batch.dart';
import '../../models/weekly_update.dart';
import '../../models/water_log.dart';
import '../../providers/fry_provider.dart';
import '../../providers/water_log_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import 'weekly_update_form.dart';
import 'fry_form_screen.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

class FryDetailScreen extends StatefulWidget {
  final FryBatch batch;

  const FryDetailScreen({super.key, required this.batch});

  @override
  State<FryDetailScreen> createState() => _FryDetailScreenState();
}

class _FryDetailScreenState extends State<FryDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FryProvider>().loadWeeklyUpdates(widget.batch.id!);
    });
  }

  int _nextWeekNumber(List<WeeklyUpdate> updates) {
    if (updates.isEmpty) return 1;
    return updates.last.weekNumber + 1;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Fry Management'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Timeline', icon: Icon(Icons.history)),
              Tab(text: 'Water Quality', icon: Icon(Icons.opacity)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              onPressed: () => HelpDialog.show(context, AppHelp.fryDetail),
              tooltip: 'Screen Help',
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FryFormScreen(batch: widget.batch),
                  ),
                );
              },
            ),
          ],
        ),
        body: Consumer<FryProvider>(
          builder: (context, provider, _) {
            final updates = provider.updates;

            return TabBarView(
              children: [
                // ── Timeline Tab ──
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBatchHeader(context, dateFormat),
                      const SizedBox(height: 24),
                      _buildTimelineHeader(context, updates),
                      const SizedBox(height: 16),
                      if (updates.isNotEmpty) ...[
                        _buildMonthSection(context, 'Month 1 (Week 1–4)',
                            updates.where((u) => u.weekNumber <= 4).toList()),
                        _buildMonthSection(context, 'Month 2 (Week 5–8)',
                            updates.where((u) => u.weekNumber > 4 && u.weekNumber <= 8).toList()),
                        _buildMonthSection(context, 'Month 3 (Week 9–12)',
                            updates.where((u) => u.weekNumber > 8 && u.weekNumber <= 12).toList()),
                        _buildMonthSection(context, 'Month 4 (Week 13–16)',
                            updates.where((u) => u.weekNumber > 12).toList()),
                      ],
                      if (updates.isEmpty) _buildEmptyTimeline(context),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
                // ── Water Quality Tab ──
                _WaterQualityTab(batchId: widget.batch.id!),
              ],
            );
          },
        ),
        floatingActionButton: _buildFAB(),
      ),
    );
  }

  Widget _buildBatchHeader(BuildContext context, DateFormat dateFormat) {
    return Container(
      decoration: AppTheme.cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (widget.batch.imagePath != null && widget.batch.imagePath!.isNotEmpty)
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Image.file(
                File(widget.batch.imagePath!),
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.batch.maleName != null || widget.batch.femaleName != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Parents: ${widget.batch.maleName ?? "?"} × ${widget.batch.femaleName ?? "?"}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.accentCyan,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      'Born: ${dateFormat.format(widget.batch.birthDate)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentCyan.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.batch.initialCount} fry',
                        style: const TextStyle(
                          color: AppTheme.accentCyan,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.batch.strainName != null) ...[
                  const SizedBox(height: 6),
                  Chip(
                    avatar: const Icon(Icons.pets, size: 14, color: AppTheme.forestGreen),
                    label: Text(widget.batch.strainName!),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader(BuildContext context, List<WeeklyUpdate> updates) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            gradient: AppTheme.greenGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Growth Timeline',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.accentCyan),
        ),
        const Spacer(),
        Text(
          '${updates.length}/16 weeks',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildEmptyTimeline(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          Icon(
            Icons.timeline,
            size: 48,
            color: AppTheme.textMuted.withOpacity(0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'No updates yet',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first weekly update',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Consumer<FryProvider>(
      builder: (context, provider, _) {
        final next = _nextWeekNumber(provider.updates);
        if (next > 16) return const SizedBox.shrink();
        return Builder(builder: (context) {
          return FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WeeklyUpdateForm(
                    fryBatchId: widget.batch.id!,
                    weekNumber: next,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: Text('Week $next'),
          );
        });
      },
    );
  }

  Widget _buildMonthSection(
      BuildContext context, String title, List<WeeklyUpdate> updates) {
    if (updates.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: AppTheme.forestGreen),
          ),
        ),
        ...updates.map((u) => _WeeklyUpdateCard(
              update: u,
              fryBatchId: widget.batch.id!,
            )),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _WaterQualityTab extends StatelessWidget {
  final String batchId;

  const _WaterQualityTab({required this.batchId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<WaterLog>>(
      future: context.read<WaterLogProvider>().fetchLogsByTank(batchId, 'FryBatch'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final logs = snapshot.data ?? [];

        if (logs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.science_outlined, size: 48, color: AppTheme.textMuted.withOpacity(0.5)),
                const SizedBox(height: 16),
                const Text('No water logs for this batch', style: TextStyle(color: AppTheme.textMuted)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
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
                  Text(
                    DateFormat('EEEE, MMM dd').format(log.date),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentCyan),
                  ),
                  const Divider(height: 24),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      if (log.ph != null) _buildParam('pH', log.ph!.toStringAsFixed(1)),
                      if (log.temperature != null) _buildParam('Temp', '${log.temperature!.toStringAsFixed(1)}°C'),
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

class _WeeklyUpdateCard extends StatelessWidget {
  final WeeklyUpdate update;
  final String fryBatchId;

  const _WeeklyUpdateCard({
    required this.update,
    required this.fryBatchId,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeeklyUpdateForm(
              fryBatchId: fryBatchId,
              weekNumber: update.weekNumber,
              update: update,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: AppTheme.cardDecoration,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Week ${update.weekNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    update.genderRatio,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Stats Grid ──
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.trending_up,
                      label: 'Survival',
                      value: '${update.survivalRate.toStringAsFixed(1)}%',
                      iconColor: AppTheme.successGreen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      icon: Icons.straighten,
                      label: 'Avg Size',
                      value: '${update.avgSize.toStringAsFixed(1)}cm',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      icon: Icons.arrow_upward,
                      label: 'Giant',
                      value: '${update.maxSize.toStringAsFixed(1)}cm',
                      iconColor: AppTheme.warningAmber,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      icon: Icons.arrow_downward,
                      label: 'Runt',
                      value: '${update.minSize.toStringAsFixed(1)}cm',
                      iconColor: AppTheme.errorRed,
                    ),
                  ),
                ],
              ),

              // ── Best Quality Image ──
              if (update.bestQualityImage != null && update.bestQualityImage!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.warningAmber.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 120,
                        width: double.infinity,
                        child: Image.file(
                          File(update.bestQualityImage!),
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        color: AppTheme.warningAmber.withOpacity(0.15),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star, size: 14, color: AppTheme.warningAmber),
                            SizedBox(width: 4),
                            Text(
                              'Best Quality – Grooming Candidate',
                              style: TextStyle(
                                color: AppTheme.warningAmber,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // ── Notes ──
              if (update.notes.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  update.notes,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
