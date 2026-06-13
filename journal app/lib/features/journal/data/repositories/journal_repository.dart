import 'package:office_life_tracker/core/storage/hive_storage.dart';
import 'package:office_life_tracker/features/journal/data/models/journal_model.dart';

class JournalRepository {
  List<JournalModel> getAllEntries() {
    final Map<dynamic, dynamic> data = HiveStorage.journalBox.toMap();
    return data.values.map((val) => JournalModel.fromMap(val as Map)).toList();
  }

  Future<void> saveEntry(JournalModel entry) async {
    await HiveStorage.journalBox.put(entry.id, entry.toMap());
  }

  Future<void> deleteEntry(String id) async {
    await HiveStorage.journalBox.delete(id);
  }
}
