import 'package:office_life_tracker/core/storage/hive_storage.dart';
import 'package:office_life_tracker/features/habit/data/models/habit_model.dart';

class HabitRepository {
  List<HabitModel> getAllHabits() {
    final Map<dynamic, dynamic> data = HiveStorage.habitsBox.toMap();
    return data.values.map((val) => HabitModel.fromMap(val as Map)).toList();
  }

  Future<void> saveHabit(HabitModel habit) async {
    await HiveStorage.habitsBox.put(habit.id, habit.toMap());
  }

  Future<void> deleteHabit(String id) async {
    await HiveStorage.habitsBox.delete(id);
  }
}
