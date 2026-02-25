import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/tank.dart';
import '../../providers/fish_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/water_log_provider.dart';
import '../../providers/treatment_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/add_water_log_sheet.dart';
import '../../widgets/add_treatment_sheet.dart';
import '../../widgets/help_dialog.dart';
import 'tank_form_screen.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/task_reminder.dart';
import '../../providers/task_provider.dart';

class TankDetailScreen extends StatefulWidget {
  final Tank tank;

  const TankDetailScreen({super.key, required this.tank});

  @override
  State<TankDetailScreen> createState() => _TankDetailScreenState();
}

class _TankDetailScreenState extends State<TankDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tank.name),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.add_task),
            tooltip: 'Add Tank Task',
            onSelected: (value) => _showTaskScheduleDialog(context, value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Feeding', child: Text('Schedule Feeding')),
              const PopupMenuItem(value: 'Change Water', child: Text('Schedule Water Change')),
              const PopupMenuItem(value: 'Test Water', child: Text('Schedule Water Test')),
              const PopupMenuItem(value: 'Custom', child: Text('Custom Task...')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TankFormScreen(tank: widget.tank),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: _showQrCode,
          ),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: AppTheme.accentCyan,
            labelColor: AppTheme.accentCyan,
            unselectedLabelColor: AppTheme.textMuted,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Occupants'),
              Tab(text: 'Water Quality'),
              Tab(text: 'Treatments'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(tank: widget.tank, onShowQr: _showQrCode),
                _OccupancyTab(tankId: widget.tank.id!),
                _WaterQualityTab(tank: widget.tank),
                _TreatmentsTab(tank: widget.tank),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Column(
      children: [
        if (widget.tank.imagePath != null)
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: FileImage(File(widget.tank.imagePath!)),
                fit: BoxFit.cover,
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.cardDecoration,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoItem(Icons.layers, 'Type', widget.tank.type),
                  _buildInfoItem(Icons.place, 'Location', widget.tank.location ?? 'N/A'),
                  _buildInfoItem(Icons.water_drop, 'Capacity', '${widget.tank.capacity ?? '?' } L'),
                ],
              ),
              if (widget.tank.notes != null && widget.tank.notes!.isNotEmpty) ...[
                const Divider(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.notes, size: 16, color: AppTheme.textMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.tank.notes!,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppTheme.accentCyan),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  void _showQrCode() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: Text('${widget.tank.name} QR Label'),
        content: SizedBox(
          width: 250,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 232,
                height: 232,
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: QrImageView(
                  data: 'tank:${widget.tank.id}',
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Print this QR and attach to the tank for quick logging.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await _saveQrCodeImage();
            },
            icon: const Icon(Icons.image),
            label: const Text('Save Image'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCyan.withOpacity(0.8),
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await _printQrCode();
            },
            icon: const Icon(Icons.print),
            label: const Text('Print PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCyan,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _printQrCode() async {
    final pdf = pw.Document();
    
    // Generate QR Code as an image for the PDF
    final qrValidationResult = QrValidator.validate(
      data: 'tank:${widget.tank.id}',
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.L,
    );
    
    if (qrValidationResult.status == QrValidationStatus.valid) {
      final qrCode = qrValidationResult.qrCode;
      final painter = QrPainter.withQr(
        qr: qrCode!,
        color: const Color(0xFF000000),
        emptyColor: const Color(0xFFFFFFFF),
        gapless: true,
      );
      
      final picData = await painter.toImageData(2048);
      if (picData != null) {
        final image = pw.MemoryImage(picData.buffer.asUint8List());

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.roll80,
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(
                      widget.tank.name,
                      style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Image(image, width: 200, height: 200),
                    pw.SizedBox(height: 10),
                    pw.Text('Molly Master Breeder', style: const pw.TextStyle(fontSize: 12)),
                  ],
                ),
              );
            },
          ),
        );

        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdf.save(),
          name: '${widget.tank.name.replaceAll(' ', '_')}_QR',
        );
      }
    }
  }

  Future<void> _saveQrCodeImage() async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: 'tank:${widget.tank.id}',
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      );

      if (qrValidationResult.status == QrValidationStatus.valid) {
        final qrCode = qrValidationResult.qrCode;
        final painter = QrPainter.withQr(
          qr: qrCode!,
          color: const Color(0xFF000000),
          emptyColor: const Color(0xFFFFFFFF),
          gapless: true,
        );

        final picData = await painter.toImageData(2048);
        if (picData != null) {
          final buffer = picData.buffer;
          Directory? dir;
          if (Platform.isAndroid) {
            dir = await getExternalStorageDirectory();
            if (dir == null) dir = await getApplicationDocumentsDirectory();
          } else {
            dir = await getDownloadsDirectory();
          }
          
          final filePath = '${dir!.path}/${widget.tank.name.replaceAll(' ', '_')}_QR.png';
          final file = File(filePath);
          await file.writeAsBytes(buffer.asUint8List(picData.offsetInBytes, picData.lengthInBytes));

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('QR Code saved to $filePath'), backgroundColor: AppTheme.forestGreen),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save Image: $e'), backgroundColor: AppTheme.warningAmber),
        );
      }
    }
  }

  void _showTaskScheduleDialog(BuildContext context, String taskType) {
    final titleCtrl = TextEditingController(
      text: taskType == 'Custom' ? 'Task for ${widget.tank.name}' : '$taskType: ${widget.tank.name}'
    );
    final notesCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0); // Default 9:00 AM

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.cardDark,
              title: Text('Schedule $taskType'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Task Title'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'Notes (Optional)'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Date'),
                            subtitle: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                            trailing: const Icon(Icons.calendar_today, color: AppTheme.accentCyan, size: 20),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (picked != null) {
                                setState(() => selectedDate = picked);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Time'),
                            subtitle: Text(selectedTime.format(context)),
                            trailing: const Icon(Icons.access_time, color: AppTheme.accentCyan, size: 20),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: selectedTime,
                              );
                              if (picked != null) {
                                setState(() => selectedTime = picked);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    
                    final combinedDateTime = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                    
                    final task = TaskReminder(
                      title: titleCtrl.text.trim(),
                      notes: notesCtrl.text.trim(),
                      dueDate: combinedDateTime,
                      sourceId: widget.tank.id,
                      createdAt: DateTime.now(),
                    );
                    await Provider.of<TaskProvider>(context, listen: false).addTask(task);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Task scheduled successfully!'), backgroundColor: AppTheme.forestGreen),
                      );
                    }
                  },
                  child: const Text('Save Task', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final Tank tank;
  final VoidCallback onShowQr;

  const _OverviewTab({required this.tank, required this.onShowQr});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tank.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(tank.imagePath!),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoItem(Icons.layers, 'Type', tank.type),
                    _buildInfoItem(Icons.place, 'Location', tank.location ?? 'N/A'),
                    _buildInfoItem(Icons.water_drop, 'Capacity', '${tank.capacity ?? '?'} L'),
                  ],
                ),
                if (tank.notes != null && tank.notes!.isNotEmpty) ...[
                  const Divider(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.notes, size: 16, color: AppTheme.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tank.notes!,
                          style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.white,
                  child: QrImageView(
                    data: 'tank:${tank.id}',
                    version: QrVersions.auto,
                    size: 60.0,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tank QR Label', style: TextStyle(fontWeight: FontWeight.bold)),
                      const Text('Print and attach to the physical tank', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                      TextButton.icon(
                        onPressed: onShowQr,
                        icon: const Icon(Icons.fullscreen, size: 16),
                        label: const Text('View Full / Print', style: TextStyle(fontSize: 12)),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppTheme.accentCyan),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

class _OccupancyTab extends StatelessWidget {
  final String tankId;

  const _OccupancyTab({required this.tankId});

  @override
  Widget build(BuildContext context) {
    final fishes = context.watch<FishProvider>().fishes.where((f) => f.tankId == tankId).toList();
    final pairs = context.watch<BreedingProvider>().pairs.where((p) => p.tankId == tankId).toList();
    final batches = context.watch<FryProvider>().batches.where((b) => b.tankId == tankId).toList();

    if (fishes.isEmpty && pairs.isEmpty && batches.isEmpty) {
      return const Center(
        child: Text('This tank is currently empty', style: TextStyle(color: AppTheme.textMuted)),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (pairs.isNotEmpty) ...[
          _buildHeader('Breeding Pairs'),
          ...pairs.map((p) => _buildItem(context, Icons.favorite, 'Pair: ${p.maleFish?.name ?? 'Unknown'} + ...', p.strainName ?? 'Master Strain')),
        ],
        if (batches.isNotEmpty) ...[
          _buildHeader('Fry Batches'),
          ...batches.map((b) => _buildItem(context, Icons.child_care, 'Batch: ${DateFormat('MMM dd').format(b.birthDate)}', '${b.initialCount} fry')),
        ],
        if (fishes.isNotEmpty) ...[
          _buildHeader('Breeder Fishes'),
          ...fishes.map((f) => _buildItem(context, Icons.set_meal, f.name, f.gender)),
        ],
      ],
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentCyan)),
    );
  }

  Widget _buildItem(BuildContext context, IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppTheme.cardDecoration,
      child: ListTile(
        leading: Icon(icon, color: AppTheme.textMuted),
        title: Text(title, style: const TextStyle(fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}

class _WaterQualityTab extends StatelessWidget {
  final Tank tank;

  const _WaterQualityTab({required this.tank});

  @override
  Widget build(BuildContext context) {
    return Consumer<WaterLogProvider>(
      builder: (context, provider, _) {
        final logs = provider.getTankLogs(tank.id!, tank.type); 

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => AddWaterLogSheet(
                      initialTankId: tank.id!,
                      initialTankType: tank.type,
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Water Log'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentCyan,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                ),
              ),
            ),
            Expanded(
              child: logs.isEmpty
                  ? const Center(child: Text('No logs for this tank', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final log = logs[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: AppTheme.cardDecoration,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('MMM dd, yyyy • HH:mm').format(log.date),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentCyan),
                              ),
                              const Divider(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (log.ph != null) _buildLogValue('pH', log.ph!.toStringAsFixed(1)),
                                  if (log.temperature != null) _buildLogValue('Temp', '${log.temperature}°'),
                                  if (log.ammonia != null) _buildLogValue('NH3', log.ammonia!.toStringAsFixed(2)),
                                ],
                              ),
                            ],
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

  Widget _buildLogValue(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _TreatmentsTab extends StatelessWidget {
  final Tank tank;

  const _TreatmentsTab({required this.tank});

  @override
  Widget build(BuildContext context) {
    return Consumer<TreatmentProvider>(
      builder: (context, provider, _) {
        final logs = provider.getTreatmentsByTank(tank.id!);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => AddTreatmentSheet(
                      initialTankId: tank.id!,
                    ),
                  );
                },
                icon: const Icon(Icons.medical_services_outlined),
                label: const Text('Log Treatment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.warningAmber,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                ),
              ),
            ),
            Expanded(
              child: logs.isEmpty
                  ? const Center(child: Text('No treatments recorded for this tank', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final log = logs[index];
                        final isCompleted = log.status == 'Completed';
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: AppTheme.cardDecoration,
                          child: ListTile(
                            leading: Icon(
                              isCompleted ? Icons.check_circle : Icons.healing,
                              color: isCompleted ? AppTheme.forestGreen : AppTheme.warningAmber,
                            ),
                            title: Text(log.diseaseName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
