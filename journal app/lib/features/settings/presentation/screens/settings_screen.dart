import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/core/widgets/custom_button.dart';
import 'package:office_life_tracker/core/storage/hive_storage.dart';
import 'package:office_life_tracker/features/settings/presentation/providers/theme_provider.dart';
import 'package:office_life_tracker/features/habit/presentation/providers/habit_provider.dart';
import 'package:office_life_tracker/features/expense/presentation/providers/expense_provider.dart';
import 'package:office_life_tracker/features/journal/presentation/providers/journal_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _hasBackupFile = false;

  @override
  void initState() {
    super.initState();
    _checkBackupStatus();
  }

  Future<void> _checkBackupStatus() async {
    final status = await HiveStorage.hasLocalBackup();
    setState(() {
      _hasBackupFile = status;
    });
  }

  void _refreshAllProviders() {
    ref.read(habitListProvider.notifier).loadHabits();
    ref.read(expenseListProvider.notifier).loadExpenses();
    ref.read(journalListProvider.notifier).loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section: Appearance
          _buildSectionHeader(theme, 'Appearance'),
          CustomCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme Mode'),
                  subtitle: Text(
                    themeMode == ThemeMode.system
                        ? 'Follow System'
                        : themeMode == ThemeMode.dark
                            ? 'Dark Theme'
                            : 'Light Theme',
                  ),
                  trailing: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        icon: Icon(Icons.settings_suggest_outlined),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (Set<ThemeMode> selection) {
                      themeNotifier.setThemeMode(selection.first);
                    },
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section: Local Backup & Restore
          _buildSectionHeader(theme, 'Local Backup & Restore'),
          CustomCard(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Save Local Backup'),
                  subtitle: const Text('Saves a backup copy inside the app folder'),
                  trailing: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    onPressed: () async {
                      try {
                        final file = await HiveStorage.backupLocally();
                        await _checkBackupStatus();
                        _showSuccessSnackBar('Backup saved to: ${file.path.split('/').last}');
                      } catch (e) {
                        _showErrorSnackBar('Backup failed: $e');
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: const Text('Restore Local Backup'),
                  subtitle: const Text('Restores from the locally saved copy'),
                  enabled: _hasBackupFile,
                  trailing: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    onPressed: _hasBackupFile ? () => _confirmLocalRestore(context) : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section: JSON Import/Export
          _buildSectionHeader(theme, 'JSON Backup File'),
          CustomCard(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined),
                  title: const Text('Export JSON File'),
                  subtitle: const Text('Create a JSON file to transfer to other devices'),
                  trailing: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    onPressed: () async {
                      try {
                        final file = await HiveStorage.backupLocally();
                        _showSuccessSnackBar('Backup file exported successfully to: ${file.path}');
                        _showPathDialog(context, file.path);
                      } catch (e) {
                        _showErrorSnackBar('Export failed: $e');
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('Import JSON File'),
                  subtitle: const Text('Restore all app data from a JSON backup file'),
                  trailing: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                    onPressed: () async {
                      try {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['json'],
                        );

                        if (result != null && result.files.single.path != null) {
                          final file = File(result.files.single.path!);
                          final jsonString = await file.readAsString();
                          final success = await HiveStorage.importFromJson(jsonString);

                          if (success) {
                            _refreshAllProviders();
                            _showSuccessSnackBar('Data imported successfully');
                          } else {
                            _showErrorSnackBar('Invalid backup file format');
                          }
                        }
                      } catch (e) {
                        _showErrorSnackBar('Import failed: $e');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section: Danger Zone
          _buildSectionHeader(theme, 'Danger Zone', color: Colors.red),
          CustomCard(
            borderSide: const BorderSide(color: Colors.red),
            backgroundColor: Colors.red.withAlpha(5),
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
              title: const Text('Clear All Data', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              subtitle: const Text('Permanently delete all habits, expenses, and journals'),
              onTap: () => _confirmWipe(context),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: color ?? theme.colorScheme.primary,
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[800],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[800],
      ),
    );
  }

  void _showPathDialog(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Backup Exported'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('A JSON backup file has been written to:'),
              const SizedBox(height: 8),
              SelectableText(
                path,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('You can copy this file to transfer your data.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _confirmLocalRestore(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Restore Data?'),
          content: const Text('This will overwrite all current habits, expenses, and journal entries. Are you sure you want to proceed?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final success = await HiveStorage.restoreLocally();
                Navigator.pop(context);
                if (success) {
                  _refreshAllProviders();
                  _showSuccessSnackBar('Local backup restored successfully');
                } else {
                  _showErrorSnackBar('Restore failed');
                }
              },
              child: const Text('Restore', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _confirmWipe(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Wipe All Data?', style: TextStyle(color: Colors.red)),
          content: const Text('This will permanently delete all habits, logs, expenses, and journal entries from this device. There is no undo.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await HiveStorage.clearAllData();
                _refreshAllProviders();
                await _checkBackupStatus();
                Navigator.pop(context);
                _showSuccessSnackBar('All database entries wiped');
              },
              child: const Text('Wipe Everything', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
