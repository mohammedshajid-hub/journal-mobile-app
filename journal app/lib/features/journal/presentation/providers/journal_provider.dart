import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:office_life_tracker/features/journal/data/models/journal_model.dart';
import 'package:office_life_tracker/features/journal/data/repositories/journal_repository.dart';

final journalRepositoryProvider = Provider((ref) => JournalRepository());

final journalListProvider = StateNotifierProvider<JournalNotifier, List<JournalModel>>((ref) {
  final repository = ref.watch(journalRepositoryProvider);
  return JournalNotifier(repository);
});

class JournalNotifier extends StateNotifier<List<JournalModel>> {
  final JournalRepository _repository;

  JournalNotifier(this._repository) : super([]) {
    loadEntries();
  }

  void loadEntries() {
    state = _repository.getAllEntries();
  }

  Future<void> addEntry({
    required String title,
    required String content,
    required String mood,
    required DateTime date,
  }) async {
    final entry = JournalModel.create(
      title: title,
      content: content,
      mood: mood,
      date: date,
    );
    await _repository.saveEntry(entry);
    loadEntries();
  }

  Future<void> updateEntry(JournalModel updatedEntry) async {
    await _repository.saveEntry(updatedEntry);
    loadEntries();
  }

  Future<void> deleteEntry(String id) async {
    await _repository.deleteEntry(id);
    loadEntries();
  }

  // Check if a journal has been logged for today
  JournalModel? getTodayEntry() {
    final now = DateTime.now();
    for (final entry in state) {
      if (entry.date.year == now.year && entry.date.month == now.month && entry.date.day == now.day) {
        return entry;
      }
    }
    return null;
  }
}

// Journal filter states
class JournalFilterState {
  final String searchQuery;
  final DateTime? selectedDate; // Null means all entries

  JournalFilterState({
    this.searchQuery = '',
    this.selectedDate,
  });

  JournalFilterState copyWith({
    String? searchQuery,
    DateTime? selectedDate,
    bool clearSelectedDate = false,
  }) {
    return JournalFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedDate: clearSelectedDate ? null : (selectedDate ?? this.selectedDate),
    );
  }
}

final journalFilterProvider = StateProvider<JournalFilterState>((ref) => JournalFilterState());

final filteredJournalProvider = Provider<List<JournalModel>>((ref) {
  final entries = ref.watch(journalListProvider);
  final filter = ref.watch(journalFilterProvider);

  return entries.where((entry) {
    // 1. Search Query
    if (filter.searchQuery.isNotEmpty) {
      final query = filter.searchQuery.toLowerCase();
      final titleMatch = entry.title.toLowerCase().contains(query);
      final contentMatch = entry.content.toLowerCase().contains(query);
      if (!titleMatch && !contentMatch) return false;
    }

    // 2. Selected Date Filter
    if (filter.selectedDate != null) {
      final filterDate = DateTime(
        filter.selectedDate!.year,
        filter.selectedDate!.month,
        filter.selectedDate!.day,
      );
      final entryDate = DateTime(
        entry.date.year,
        entry.date.month,
        entry.date.day,
      );
      if (!entryDate.isAtSameMomentAs(filterDate)) return false;
    }

    return true;
  }).toList()..sort((a, b) => b.date.compareTo(a.date)); // Newest first
});
