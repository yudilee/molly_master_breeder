import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/ancestry_node.dart';

class PdfGenerator {
  static Future<Uint8List> generateCertificate(AncestryNode fish, {String? farmName, String? farmLogoPath}) async {
    final pdf = pw.Document();

    pw.ImageProvider logoImage;
    if (farmLogoPath != null && farmLogoPath.isNotEmpty) {
      final logoFile = File(farmLogoPath);
      if (await logoFile.exists()) {
        final bytes = await logoFile.readAsBytes();
        logoImage = pw.MemoryImage(bytes);
      } else {
        logoImage = await imageFromAssetBundle('assets/logo.png');
      }
    } else {
      logoImage = await imageFromAssetBundle('assets/logo.png');
    }
    
    final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();
    final headerTitle = (farmName != null && farmName.isNotEmpty) ? farmName.toUpperCase() : 'MOLLY MASTER BREEDER';
    
    // Load fish image if available
    pw.ImageProvider? fishImage;
    if (fish.imagePath != null && fish.imagePath!.isNotEmpty) {
      final file = File(fish.imagePath!);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        fishImage = pw.MemoryImage(bytes);
      }
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(32),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blue900, width: 4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Image(logoImage, width: 60, height: 60),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(headerTitle,
                            style: pw.TextStyle(
                                font: fontBold,
                                fontSize: 24,
                                color: PdfColors.blue900)),
                        pw.Text('Certificate of Authenticity',
                            style: pw.TextStyle(
                                font: font,
                                fontSize: 18,
                                color: PdfColors.grey700)),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 32),
                pw.Text(
                  'This certifies that the Molly fish named',
                  style: pw.TextStyle(font: font, fontSize: 16),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  fish.name,
                  style: pw.TextStyle(
                      font: fontBold, fontSize: 32, color: PdfColors.blue800),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'is a registered breeder fish of origin: ${fish.origin}',
                  style: pw.TextStyle(font: font, fontSize: 16),
                ),
                pw.SizedBox(height: 32),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (fishImage != null)
                      pw.Container(
                        width: 150,
                        height: 150,
                        decoration: pw.BoxDecoration(
                          border:
                              pw.Border.all(color: PdfColors.grey400, width: 2),
                          image: pw.DecorationImage(
                            image: fishImage,
                            fit: pw.BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      pw.Container(
                        width: 150,
                        height: 150,
                        decoration: pw.BoxDecoration(
                          border:
                              pw.Border.all(color: PdfColors.grey400, width: 2),
                        ),
                        child: pw.Center(
                          child: pw.Text('No Image Available',
                              style: pw.TextStyle(
                                  font: font, color: PdfColors.grey500)),
                        ),
                      ),
                    pw.SizedBox(width: 32),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Pedigree Tree',
                              style: pw.TextStyle(font: fontBold, fontSize: 18)),
                          pw.SizedBox(height: 12),
                          _buildPedigreeTree(fish, font, fontBold),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Generated on: ${DateFormat('MMMM dd, yyyy').format(DateTime.now())}',
                      style: pw.TextStyle(font: font, fontSize: 12),
                    ),
                    pw.Text(
                      'Authorized Signature _________________',
                      style: pw.TextStyle(font: font, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildPedigreeTree(
      AncestryNode node, pw.Font font, pw.Font fontBold) {
    if (node.parents.isEmpty) {
      return pw.Text('Unknown Ancestry',
          style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: node.parents.map((parent) {
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Row(
            children: [
              pw.Text(parent.gender == 'Male' ? '♂ ' : '♀ ',
                  style: pw.TextStyle(
                      font: font,
                      color: parent.gender == 'Male'
                          ? PdfColors.blue
                          : PdfColors.pink)),
              pw.Text(parent.name,
                  style: pw.TextStyle(font: fontBold, fontSize: 14)),
            ],
          ),
        );
      }).toList(),
    );
  }
}
