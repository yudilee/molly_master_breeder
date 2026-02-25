import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../models/ancestry_node.dart';
import '../../providers/config_provider.dart';
import '../../utils/pdf_generator.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';

class CertificateScreen extends StatelessWidget {
  final AncestryNode fish;

  const CertificateScreen({super.key, required this.fish});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Authenticity Certificate'),
        backgroundColor: AppTheme.cardDark,
        elevation: 0,
      ),
      body: PdfPreview(
        build: (format) async {
          final config = context.read<ConfigProvider>();
          try {
            return await PdfGenerator.generateCertificate(
              fish,
              farmName: config.farmName,
              farmLogoPath: config.farmLogoPath,
            );
          } catch (e, stackTrace) {
            debugPrint('Error generating PDF: $e\n$stackTrace');
            rethrow;
          }
        },
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        initialPageFormat: PdfPageFormat.a4.landscape,
        pdfFileName: 'certificate_${fish.name.replaceAll(' ', '_')}.pdf',
        previewPageMargin: const EdgeInsets.all(16),
        scrollViewDecoration: BoxDecoration(
          color: AppTheme.cardDark,
        ),
      ),
    );
  }
}
