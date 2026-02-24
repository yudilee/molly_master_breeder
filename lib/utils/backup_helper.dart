import 'dart:io';
import 'package:flutter/material.dart';
import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

class BackupHelper {
  /// Compresses the database and images into a zip and asks user where to save it
  static Future<void> createBackup(BuildContext context) async {
    try {
      // 1. Get paths
      final dbFolder = await getDatabasesPath();
      final dbFile = File(p.join(dbFolder, 'molly_master_breeder.db'));
      
      final appDocsDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDocsDir.path, 'molly_images'));

      // 2. Create archive
      final archive = Archive();

      // Add database
      if (await dbFile.exists()) {
        final dbBytes = await dbFile.readAsBytes();
        archive.addFile(ArchiveFile('molly_master_breeder.db', dbBytes.length, dbBytes));
      }

      // Add images
      if (await imagesDir.exists()) {
        final files = imagesDir.listSync(recursive: true);
        for (var file in files) {
          if (file is File) {
            final fileName = p.basename(file.path);
            final fileBytes = await file.readAsBytes();
            archive.addFile(ArchiveFile('molly_images/$fileName', fileBytes.length, fileBytes));
          }
        }
      }

      // 3. Ask user where to save it
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Molly Backup',
        fileName: 'molly_backup_\${DateTime.now().millisecondsSinceEpoch}.zip',
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );

      if (outputFile != null) {
        final encodedData = ZipEncoder().encode(archive);
        final zipFile = File(outputFile);
        await zipFile.writeAsBytes(encodedData);
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Backup saved to $outputFile')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    }
  }

  /// Restores a database and images entirely from a picked zip file
  static Future<bool> restoreBackup(BuildContext context) async {
    try {
      // 1. Pick a file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );

      if (result != null && result.files.single.path != null) {
        final zipFile = File(result.files.single.path!);
        
        // 2. Read contents
        final bytes = await zipFile.readAsBytes();
        final archive = ZipDecoder().decodeBytes(bytes);

        // 3. Target paths
        final dbFolder = await getDatabasesPath();
        final appDocsDir = await getApplicationDocumentsDirectory();
        final imagesDir = Directory(p.join(appDocsDir.path, 'molly_images'));

        // 4. Extract
        for (final file in archive) {
          final filename = file.name;
          if (file.isFile) {
            final data = file.content as List<int>;
            
            if (filename == 'molly_master_breeder.db') {
              // Restore Database
              final dbOutputFile = File(p.join(dbFolder, 'molly_master_breeder.db'));
              await dbOutputFile.writeAsBytes(data, flush: true);
            } else if (filename.startsWith('molly_images/')) {
              // Restore Image
              if (!await imagesDir.exists()) {
                await imagesDir.create(recursive: true);
              }
              final imageName = p.basename(filename);
              final imageOutputFile = File(p.join(imagesDir.path, imageName));
              await imageOutputFile.writeAsBytes(data, flush: true);
            }
          }
        }
        return true;
      }
      return false; // User canceled
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
      return false;
    }
  }
}
