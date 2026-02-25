import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/config_provider.dart';
import '../../theme/app_theme.dart';
import '../../services/google_drive_service.dart';
import '../../utils/backup_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GoogleDriveService _driveService = GoogleDriveService();
  bool _isSigningIn = false;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _checkSignIn();
  }

  Future<void> _checkSignIn() async {
    setState(() => _isSigningIn = true);
    await _driveService.isSignedIn();
    if (mounted) {
      setState(() => _isSigningIn = false);
    }
  }

  Future<void> _handleSignIn() async {
    setState(() => _isSigningIn = true);
    final success = await _driveService.signIn();
    if (mounted) {
      setState(() => _isSigningIn = false);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to sign in to Google Drive')),
        );
      }
    }
  }

  Future<void> _handleSignOut() async {
    setState(() => _isSigningIn = true);
    await _driveService.signOut();
    if (mounted) {
      setState(() => _isSigningIn = false);
    }
  }

  Future<void> _handleCloudBackup() async {
    setState(() => _isSyncing = true);
    try {
      final zipFile = await BackupHelper.createBackupFile();
      final fileId = await _driveService.uploadBackup(zipFile, 'molly_master_breeder_backup.zip');
      if (mounted) {
        if (fileId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Backup uploaded to Google Drive successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload backup')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _handleCloudRestore() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Restore from Cloud?', style: TextStyle(color: Colors.white)),
        content: const Text('This will overwrite your current local data with the latest cloud backup. Are you sure?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore', style: TextStyle(color: Colors.white)),
          ),
        ],
      )
    );

    if (confirm != true) return;

    setState(() => _isSyncing = true);
    try {
      final tempDir = await Directory.systemTemp.createTemp('molly_restore_');
      final targetPath = '${tempDir.path}/downloaded_backup.zip';
      
      final zipFile = await _driveService.downloadBackup('molly_master_breeder_backup.zip', targetPath);
      
      if (zipFile != null) {
        await BackupHelper.restoreFromFile(zipFile);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data restored successfully! Please restart the app.')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No backup found on Google Drive')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings'),
      ),
      body: Consumer<ConfigProvider>(
        builder: (context, config, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle(context, 'Farm Branding'),
              _buildSettingCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.business, color: AppTheme.accentCyan),
                      title: const Text('Farm Name'),
                      subtitle: const Text('Display name for app and certificates'),
                      trailing: SizedBox(
                        width: 150,
                        child: TextField(
                          decoration: AppTheme.inputDecoration('Name'),
                          controller: TextEditingController(text: config.farmName)
                            ..selection = TextSelection.fromPosition(
                              TextPosition(offset: config.farmName.length),
                            ),
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              config.setFarmName(value);
                            }
                          },
                        ),
                      ),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.image, color: AppTheme.accentCyan),
                      title: const Text('Farm Logo'),
                      subtitle: const Text('Used for branding and certificates'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (config.farmLogoPath != null && config.farmLogoPath!.isNotEmpty)
                            Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                image: DecorationImage(
                                  image: FileImage(File(config.farmLogoPath!)),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: AppTheme.accentCyan),
                            onPressed: () async {
                              final picker = ImagePicker();
                              final image = await picker.pickImage(source: ImageSource.gallery);
                              if (image != null) {
                                await config.setFarmLogo(image.path);
                              }
                            },
                          ),
                          if (config.farmLogoPath != null && config.farmLogoPath!.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.delete, color: AppTheme.errorRed),
                              onPressed: () => config.setFarmLogo(null),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'Measurement Units'),
              _buildSettingCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.thermostat, color: AppTheme.accentCyan),
                      title: const Text('Temperature Unit'),
                      subtitle: Text('Current: ${config.tempUnit}'),
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'Celsius', label: Text('°C')),
                          ButtonSegment(value: 'Fahrenheit', label: Text('°F')),
                        ],
                        selected: {config.tempUnit},
                        onSelectionChanged: (Set<String> newSelection) {
                          config.setTempUnit(newSelection.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'Sales & Finance'),
              _buildSettingCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.payments, color: AppTheme.successGreen),
                      title: const Text('Currency Symbol'),
                      subtitle: const Text('Used for price and profit tracking'),
                      trailing: SizedBox(
                        width: 80,
                        child: TextField(
                          textAlign: TextAlign.center,
                          decoration: AppTheme.inputDecoration('').copyWith(
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          controller: TextEditingController(text: config.currencySymbol)
                            ..selection = TextSelection.fromPosition(
                              TextPosition(offset: config.currencySymbol.length),
                            ),
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              config.setCurrencySymbol(value);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'Cloud Sync & Backup'),
              _buildSettingCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud, color: AppTheme.accentCyan),
                      title: const Text('Google Drive Sync'),
                      subtitle: Text(_driveService.currentUser?.email ?? 'Not signed in'),
                      trailing: _isSigningIn 
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                          : ElevatedButton(
                              onPressed: _driveService.currentUser == null ? _handleSignIn : _handleSignOut,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _driveService.currentUser == null ? AppTheme.accentCyan : AppTheme.surfaceDark,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(_driveService.currentUser == null ? 'Sign In' : 'Sign Out'),
                            ),
                    ),
                    if (_driveService.currentUser != null) ...[
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: const Icon(Icons.cloud_upload, color: AppTheme.successGreen),
                        title: const Text('Backup to Drive'),
                        subtitle: const Text('Uploads current database and photos'),
                        trailing: _isSyncing
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                            : IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                onPressed: _handleCloudBackup,
                              ),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: const Icon(Icons.cloud_download, color: AppTheme.warningAmber),
                        title: const Text('Restore from Drive'),
                        subtitle: const Text('Overwrites local data with cloud backup'),
                        trailing: _isSyncing
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                            : IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                onPressed: _handleCloudRestore,
                              ),
                      ),
                    ]
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Center(
                child: Text(
                  'Molly Master Breeder v1.0.0',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.accentCyan,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required Widget child}) {
    return Container(
      decoration: AppTheme.cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
