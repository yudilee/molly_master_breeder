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
      final zipFile = await createBackupFile();

      // Ask user where to save it
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Molly Backup',
        fileName: 'molly_backup_\${DateTime.now().millisecondsSinceEpoch}.zip',
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );

      if (outputFile != null) {
        final encodedData = await zipFile.readAsBytes();
        final saveFile = File(outputFile);
        await saveFile.writeAsBytes(encodedData);
        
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

  /// Creates a temporary zip file containing the DB and images
  static Future<File> createBackupFile() async {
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

    final encodedData = ZipEncoder().encode(archive);
    final tempDir = await getTemporaryDirectory();
    final zipFile = File(p.join(tempDir.path, 'molly_cloud_backup.zip'));
    await zipFile.writeAsBytes(encodedData!);
    return zipFile;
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
        await restoreFromFile(zipFile);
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

  /// Restores database and images from a given zip file
  static Future<void> restoreFromFile(File zipFile) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final dbFolder = await getDatabasesPath();
    final appDocsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDocsDir.path, 'molly_images'));

    for (final file in archive) {
      final filename = file.name;
      if (file.isFile) {
        final data = file.content as List<int>;
        
        if (filename == 'molly_master_breeder.db') {
          final dbOutputFile = File(p.join(dbFolder, 'molly_master_breeder.db'));
          await dbOutputFile.writeAsBytes(data, flush: true);
        } else if (filename.startsWith('molly_images/')) {
          if (!await imagesDir.exists()) {
            await imagesDir.create(recursive: true);
          }
          final imageName = p.basename(filename);
          final imageOutputFile = File(p.join(imagesDir.path, imageName));
          await imageOutputFile.writeAsBytes(data, flush: true);
        }
      }
    }
  }

}
