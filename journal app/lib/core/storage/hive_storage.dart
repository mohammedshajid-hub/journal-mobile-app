import 'dart:convert';
import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

class HiveStorage {
  static const String habitsBoxName = 'habits_box';
  static const String expensesBoxName = 'expenses_box';
  static const String journalBoxName = 'journal_box';
  static const String settingsBoxName = 'settings_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(habitsBoxName);
    await Hive.openBox(expensesBoxName);
    await Hive.openBox(journalBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box get habitsBox => Hive.box(habitsBoxName);
  static Box get expensesBox => Hive.box(expensesBoxName);
  static Box get journalBox => Hive.box(journalBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);

  static Future<void> clearAllData() async {
    await habitsBox.clear();
    await expensesBox.clear();
    await journalBox.clear();
    await settingsBox.clear();
  }

  // Exports all database data to a single JSON string
  static String exportToJson() {
    final Map<String, dynamic> backupData = {
      'version': 1,
      'timestamp': DateTime.now().toIso8601String(),
      'habits': _cleanMap(habitsBox.toMap()),
      'expenses': _cleanMap(expensesBox.toMap()),
      'journal': _cleanMap(journalBox.toMap()),
      'settings': _cleanMap(settingsBox.toMap()),
    };
    return jsonEncode(backupData);
  }

  // Helper to safely convert dynamic maps to standard string-keyed maps
  static Map<String, dynamic> _cleanMap(Map dynamicMap) {
    final Map<String, dynamic> clean = {};
    dynamicMap.forEach((key, value) {
      if (value is Map) {
        clean[key.toString()] = _cleanMap(value);
      } else if (value is List) {
        clean[key.toString()] = value.map((item) {
          if (item is Map) return _cleanMap(item);
          return item;
        }).toList();
      } else {
        clean[key.toString()] = value;
      }
    });
    return clean;
  }

  // Imports all database data from a JSON string
  static Future<bool> importFromJson(String jsonString) async {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Validation check
      if (!data.containsKey('habits') || !data.containsKey('expenses') || !data.containsKey('journal')) {
        return false;
      }

      await clearAllData();

      final habits = data['habits'] as Map<String, dynamic>;
      final expenses = data['expenses'] as Map<String, dynamic>;
      final journal = data['journal'] as Map<String, dynamic>;
      final settings = data['settings'] as Map<String, dynamic>?;

      for (var entry in habits.entries) {
        await habitsBox.put(entry.key, entry.value);
      }
      for (var entry in expenses.entries) {
        await expensesBox.put(entry.key, entry.value);
      }
      for (var entry in journal.entries) {
        await journalBox.put(entry.key, entry.value);
      }
      if (settings != null) {
        for (var entry in settings.entries) {
          await settingsBox.put(entry.key, entry.value);
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // Local physical file backup (Saves to user documents folder)
  static Future<File> backupLocally() async {
    final String dataJson = exportToJson();
    final directory = await getApplicationDocumentsDirectory();
    final backupFile = File('${directory.path}/officelifetracker_local_backup.json');
    return await backupFile.writeAsString(dataJson);
  }

  // Local physical file restore (Restores from user documents folder)
  static Future<bool> restoreLocally() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupFile = File('${directory.path}/officelifetracker_local_backup.json');
      if (!await backupFile.exists()) {
        return false;
      }
      final String jsonString = await backupFile.readAsString();
      return await importFromJson(jsonString);
    } catch (_) {
      return false;
    }
  }

  // Check if a local backup file exists
  static Future<bool> hasLocalBackup() async {
    final directory = await getApplicationDocumentsDirectory();
    final backupFile = File('${directory.path}/officelifetracker_local_backup.json');
    return await backupFile.exists();
  }
}
