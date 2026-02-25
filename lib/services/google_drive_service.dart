import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart' as auth;
import 'package:http/http.dart' as http;

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class GoogleDriveService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveAppdataScope,
      drive.DriveApi.driveFileScope,
    ],
  );

  GoogleSignInAccount? _currentUser;
  drive.DriveApi? _driveApi;

  GoogleSignInAccount? get currentUser => _currentUser;

  Future<bool> signIn() async {
    try {
      _currentUser = await _googleSignIn.signIn();
      if (_currentUser != null) {
        final headers = await _currentUser!.authHeaders;
        final client = GoogleAuthClient(headers);
        _driveApi = drive.DriveApi(client);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
    _driveApi = null;
  }

  Future<bool> isSignedIn() async {
    _currentUser = await _googleSignIn.signInSilently();
    if (_currentUser != null) {
      final headers = await _currentUser!.authHeaders;
      final client = GoogleAuthClient(headers);
      _driveApi = drive.DriveApi(client);
      return true;
    }
    return false;
  }

  Future<String?> uploadBackup(File file, String fileName) async {
    if (_driveApi == null) throw Exception('Not signed in');

    try {
      // Check if file already exists in AppData
      final query = "name = '\$fileName' and 'appDataFolder' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(q: query, spaces: 'appDataFolder');
      
      drive.File? driveFile;
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        driveFile = fileList.files!.first;
      }

      final media = drive.Media(file.openRead(), file.lengthSync());
      final driveFileToSave = drive.File()
        ..name = fileName
        ..parents = ['appDataFolder'];

      if (driveFile != null && driveFile.id != null) {
        // Update existing
        final result = await _driveApi!.files.update(
          driveFileToSave, 
          driveFile.id!, 
          uploadMedia: media
        );
        return result.id;
      } else {
        // Create new
        final result = await _driveApi!.files.create(
          driveFileToSave, 
          uploadMedia: media
        );
        return result.id;
      }
    } catch (e) {
      debugPrint('Upload Error: $e');
      return null;
    }
  }

  Future<File?> downloadBackup(String fileName, String targetPath) async {
    if (_driveApi == null) throw Exception('Not signed in');

    try {
      final query = "name = '\$fileName' and 'appDataFolder' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(q: query, spaces: 'appDataFolder');

      if (fileList.files == null || fileList.files!.isEmpty) {
        return null; // Backup not found on drive
      }

      final fileId = fileList.files!.first.id;
      if (fileId == null) return null;

      final response = await _driveApi!.files.get(fileId, downloadOptions: drive.DownloadOptions.metadata) as drive.File;
      
      final media = await _driveApi!.files.get(fileId, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
      
      final saveFile = File(targetPath);
      final List<int> dataStore = [];
      await for (var data in media.stream) {
        dataStore.addAll(data);
      }
      await saveFile.writeAsBytes(dataStore);
      return saveFile;
      
    } catch (e) {
      debugPrint('Download Error: $e');
      return null;
    }
  }
}
