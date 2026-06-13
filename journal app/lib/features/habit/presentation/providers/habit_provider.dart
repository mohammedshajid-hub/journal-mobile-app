import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:office_life_tracker/features/habit/data/models/habit_model.dart';
import 'package:office_life_tracker/features/habit/data/repositories/habit_repository.dart';

final habitRepositoryProvider = Provider((ref) => HabitRepository());

final habitListProvider = StateNotifierProvider<HabitNotifier, List<HabitModel>>((ref) {
  final repository = ref.watch(habitRepositoryProvider);
  return HabitNotifier(repository);
});

class HabitNotifier extends StateNotifier<List<HabitModel>> {
  final HabitRepository _repository;

  HabitNotifier(this._repository) : super([]) {
    loadHabits();
  }

  void loadHabits() {
    state = _repository.getAllHabits();
  }

  Future<void> addHabit({
    required String name,
    required String description,
    required int colorValue,
    required String iconName,
    required int dailyTarget,
  }) async {
    final habit = HabitModel.create(
      name: name,
      description: description,
      colorValue: colorValue,
      iconName: iconName,
      dailyTarget: dailyTarget,
    );
    await _repository.saveHabit(habit);
    loadHabits();
  }

  Future<void> updateHabit(HabitModel updatedHabit) async {
    await _repository.saveHabit(updatedHabit);
    loadHabits();
  }

  Future<void> deleteHabit(String id) async {
    await _repository.deleteHabit(id);
    loadHabits();
  }

  // Toggle or increment completion for a specific date
  Future<void> incrementProgress(String habitId, DateTime date) async {
    final habit = state.firstWhere((h) => h.id == habitId);
    final dateKey = _formatDateKey(date);
    final currentProgress = habit.history[dateKey] ?? 0;
    
    // Toggle completed or increment progress
    int newProgress = currentProgress + 1;
    if (newProgress > habit.dailyTarget) {
      newProgress = 0; // Reset progress if double-clicked past target (toggles completion)
    }

    final newHistory = Map<String, int>.from(habit.history);
    if (newProgress == 0) {
      newHistory.remove(dateKey);
    } else {
      newHistory[dateKey] = newProgress;
    }

    final updated = habit.copyWith(history: newHistory);
    await _repository.saveHabit(updated);
    loadHabits();
  }

  // Set specific progress
  Future<void> setProgress(String habitId, DateTime date, int progress) async {
    final habit = state.firstWhere((h) => h.id == habitId);
    final dateKey = _formatDateKey(date);
    
    final newHistory = Map<String, int>.from(habit.history);
    if (progress <= 0) {
      newHistory.remove(dateKey);
    } else {
      newHistory[dateKey] = progress > habit.dailyTarget ? habit.dailyTarget : progress;
    }

    final updated = habit.copyWith(history: newHistory);
    await _repository.saveHabit(updated);
    loadHabits();
  }

  // Helper date formatting
  static String _formatDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  // Streak calculations
  int getCategoryCount() => state.length;

  int calculateCurrentStreak(HabitModel habit) {
    int streak = 0;
    DateTime date = DateTime.now();
    
    final dateKey = _formatDateKey(date);
    final yesterdayKey = _formatDateKey(date.subtract(const Duration(days: 1)));

    final todayCompleted = (habit.history[dateKey] ?? 0) >= habit.dailyTarget;
    final yesterdayCompleted = (habit.history[yesterdayKey] ?? 0) >= habit.dailyTarget;

    if (!todayCompleted && !yesterdayCompleted) {
      return 0;
    }

    DateTime checkDate = todayCompleted ? date : date.subtract(const Duration(days: 1));
    while (true) {
      final key = _formatDateKey(checkDate);
      if ((habit.history[key] ?? 0) >= habit.dailyTarget) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int calculateLongestStreak(HabitModel habit) {
    final completedDates = habit.history.entries
        .where((e) => e.value >= habit.dailyTarget)
        .map((e) => DateTime.parse(e.key))
        .toList();

    if (completedDates.isEmpty) return 0;
    
    // Sort chronologically
    completedDates.sort();

    int longest = 1;
    int current = 1;

    for (int i = 0; i < completedDates.length - 1; i++) {
      final date1 = DateTime(completedDates[i].year, completedDates[i].month, completedDates[i].day);
      final date2 = DateTime(completedDates[i + 1].year, completedDates[i + 1].month, completedDates[i + 1].day);
      final diff = date2.difference(date1).inDays;

      if (diff == 1) {
        current++;
        if (current > longest) {
          longest = current;
        }
      } else if (diff > 1) {
        current = 1;
      }
    }

    return longest;
  }

  // Habits completed today
  int getCompletedHabitsCountToday() {
    final todayKey = _formatDateKey(DateTime.now());
    int count = 0;
    for (final habit in state) {
      if ((habit.history[todayKey] ?? 0) >= habit.dailyTarget) {
        count++;
      }
    }
    return count;
  }

  // Completion percentage of a habit over a period (e.g. 30 days)
  double getCompletionRate(HabitModel habit, int days) {
    if (days <= 0) return 0;
    int completedDays = 0;
    final now = DateTime.now();

    for (int i = 0; i < days; i++) {
      final checkDate = now.subtract(Duration(days: i));
      final key = _formatDateKey(checkDate);
      if ((habit.history[key] ?? 0) >= habit.dailyTarget) {
        completedDays++;
      }
    }

    return completedDays / days;
  }

  // Weekly progress list of booleans (last 7 days starting from 6 days ago to today)
  List<bool> getWeeklyProgress(HabitModel habit) {
    final List<bool> progress = [];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = _formatDateKey(date);
      progress.add((habit.history[key] ?? 0) >= habit.dailyTarget);
    }
    return progress;
  }
}
