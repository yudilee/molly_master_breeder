import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../providers/water_log_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';
import '../../models/water_log.dart';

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
      builder: (context) => const _AddWaterLogSheet(),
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
                DateFormat('EEEE, MMM dd, yyyy').format(log.date),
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
              if (log.temperature != null) _buildParam('Temp', '${log.temperature!.toStringAsFixed(1)}°C', Icons.thermostat),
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

class _AddWaterLogSheet extends StatefulWidget {
  const _AddWaterLogSheet();

  @override
  State<_AddWaterLogSheet> createState() => _AddWaterLogSheetState();
}

class _AddWaterLogSheetState extends State<_AddWaterLogSheet> {
  final _phController = TextEditingController();
  final _tempController = TextEditingController();
  final _ammoniaController = TextEditingController();
  final _nitriteController = TextEditingController();
  final _nitrateController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _tankType = 'General';
  String? _selectedTankId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BreedingProvider>().loadPairs();
      context.read<FryProvider>().loadBatches();
    });
  }

  void _submit() {
    final log = WaterLog(
      id: const Uuid().v4(),
      date: _selectedDate,
      ph: double.tryParse(_phController.text),
      temperature: double.tryParse(_tempController.text),
      ammonia: double.tryParse(_ammoniaController.text),
      nitrite: double.tryParse(_nitriteController.text),
      nitrate: double.tryParse(_nitrateController.text),
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      tankId: _tankType == 'General' ? null : _selectedTankId,
      tankType: _tankType,
      createdAt: DateTime.now(),
    );

    context.read<WaterLogProvider>().addLog(log);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('New Water Quality Log', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            // ── Tank Selector ──
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _tankType,
                    decoration: AppTheme.inputDecoration('Log Type'),
                    items: const [
                      DropdownMenuItem(value: 'General', child: Text('General Tank')),
                      DropdownMenuItem(value: 'BreedingPair', child: Text('Breeding Pair')),
                      DropdownMenuItem(value: 'FryBatch', child: Text('Fry Batch')),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _tankType = val!;
                        _selectedTankId = null;
                      });
                    },
                  ),
                ),
              ],
            ),
            if (_tankType != 'General') ...[
              const SizedBox(height: 12),
              if (_tankType == 'BreedingPair')
                Consumer<BreedingProvider>(
                  builder: (context, provider, _) => DropdownButtonFormField<String>(
                    value: _selectedTankId,
                    decoration: AppTheme.inputDecoration('Select Pair'),
                    items: provider.pairs
                        .map((p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.strainName ?? 'Unnamed Pair'),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedTankId = val),
                  ),
                )
              else
                Consumer<FryProvider>(
                  builder: (context, provider, _) => DropdownButtonFormField<String>(
                    value: _selectedTankId,
                    decoration: AppTheme.inputDecoration('Select Batch'),
                    items: provider.batches
                        .map((b) => DropdownMenuItem(
                              value: b.id,
                              child: Text(b.strainName ?? 'Unnamed Batch'),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedTankId = val),
                  ),
                ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildField(_phController, 'pH', Icons.science)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(_tempController, 'Temp (°C)', Icons.thermostat)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildField(_ammoniaController, 'Ammonia', Icons.warning_amber)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(_nitriteController, 'Nitrite', Icons.warning_amber)),
              ],
            ),
            const SizedBox(height: 12),
            _buildField(_nitrateController, 'Nitrate', Icons.warning_amber),
            const SizedBox(height: 12),
            _buildField(_notesController, 'Notes', Icons.note, maxLines: 2),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              style: AppTheme.primaryButtonStyle.copyWith(
                minimumSize: WidgetStateProperty.all(const Size(double.infinity, 50)),
              ),
              child: const Text('Save Log'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: maxLines == 1 ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: AppTheme.inputDecoration(label).copyWith(
        prefixIcon: Icon(icon, size: 20),
      ),
      maxLines: maxLines,
    );
  }
}
