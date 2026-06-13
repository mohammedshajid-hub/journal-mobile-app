import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/core/widgets/custom_button.dart';
import 'package:office_life_tracker/features/journal/data/models/journal_model.dart';
import 'package:office_life_tracker/features/journal/presentation/providers/journal_provider.dart';
import 'package:office_life_tracker/features/journal/presentation/screens/journal_entry_screen.dart';
import 'package:office_life_tracker/features/settings/presentation/screens/settings_screen.dart';

// Mood Config
const Map<String, String> moodEmojis = {
  'Excellent': '😄',
  'Good': '🙂',
  'Normal': '😐',
  'Bad': '🙁',
  'Stressed': '😫',
};

const Map<String, Color> moodColors = {
  'Excellent': Color(0xFFF59E0B), // Amber
  'Good': Color(0xFF10B981), // Emerald
  'Normal': Color(0xFF3B82F6), // Blue
  'Bad': Color(0xFFF97316), // Orange
  'Stressed': Color(0xFFEF4444), // Red
};

class JournalListScreen extends ConsumerStatefulWidget {
  const JournalListScreen({super.key});

  @override
  ConsumerState<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends ConsumerState<JournalListScreen> {
  DateTime _calendarMonth = DateTime.now();
  bool _showCalendar = false;

  @override
  Widget build(BuildContext context) {
    final allEntries = ref.watch(journalListProvider);
    final filteredEntries = ref.watch(filteredJournalProvider);
    final filterState = ref.watch(journalFilterProvider);
    final filterNotifier = ref.read(journalFilterProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Journal'),
        actions: [
          IconButton(
            icon: Icon(_showCalendar ? Icons.calendar_today : Icons.calendar_month_outlined),
            onPressed: () {
              setState(() {
                _showCalendar = !_showCalendar;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              onChanged: (val) {
                filterNotifier.state = filterState.copyWith(searchQuery: val);
              },
              decoration: InputDecoration(
                hintText: 'Search journal entries...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding: const EdgeInsets.all(10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          // Calendar View Header
          if (_showCalendar) ...[
            _buildCalendarHeader(theme, filterState, filterNotifier, allEntries),
            const Divider(),
          ],

          // Active Date Filter Indicator
          if (filterState.selectedDate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Filtered Date: ${DateFormat('MMMM d, yyyy').format(filterState.selectedDate!)}',
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        filterNotifier.state = filterState.copyWith(clearSelectedDate: true);
                      },
                      child: Icon(Icons.close, size: 14, color: theme.colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ),

          // Journal entries list
          Expanded(
            child: filteredEntries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_note, size: 64, color: Colors.grey.withAlpha(120)),
                        const SizedBox(height: 16),
                        Text(
                          'No journal entries',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Write about your day to reflect!',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        CustomButton(
                          text: 'Write Entry',
                          icon: Icons.add,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const JournalEntryScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = filteredEntries[index];
                      final dateDayStr = DateFormat('dd').format(entry.date);
                      final dateMonthStr = DateFormat('MMM').format(entry.date);
                      final dateYearStr = DateFormat('yyyy').format(entry.date);
                      final moodColor = moodColors[entry.mood] ?? Colors.blue;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: CustomCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => JournalEntryScreen(entry: entry),
                              ),
                            );
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Date badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withAlpha(15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      dateDayStr,
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    Text(
                                      dateMonthStr.toUpperCase(),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      dateYearStr,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Title and Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.title.isEmpty ? 'Untitled Entry' : entry.title,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      entry.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Mood Badge
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: moodColor.withAlpha(20),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  moodEmojis[entry.mood] ?? '😐',
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: filteredEntries.isNotEmpty
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const JournalEntryScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildCalendarHeader(
    ThemeData theme,
    JournalFilterState filterState,
    StateController<JournalFilterState> filterNotifier,
    List<JournalModel> allEntries,
  ) {
    final daysInMonth = _getDaysInMonth(_calendarMonth.year, _calendarMonth.month);
    final firstDayOffset = DateTime(_calendarMonth.year, _calendarMonth.month, 1).weekday - 1;

    // Check which days of this month have journal entries
    final Set<int> entryDays = {};
    for (final entry in allEntries) {
      if (entry.date.year == _calendarMonth.year && entry.date.month == _calendarMonth.month) {
        entryDays.add(entry.date.day);
      }
    }

    final weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatMonthName(_calendarMonth),
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 20),
                    onPressed: () {
                      setState(() {
                        _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1);
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 20),
                    onPressed: () {
                      setState(() {
                        _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1);
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdayLabels.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth + firstDayOffset,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.2,
            ),
            itemBuilder: (context, index) {
              if (index < firstDayOffset) {
                return const SizedBox.shrink();
              }

              final dayNum = index - firstDayOffset + 1;
              final dayDate = DateTime(_calendarMonth.year, _calendarMonth.month, dayNum);
              final hasEntry = entryDays.contains(dayNum);
              
              final isSelected = filterState.selectedDate != null &&
                  filterState.selectedDate!.year == dayDate.year &&
                  filterState.selectedDate!.month == dayDate.month &&
                  filterState.selectedDate!.day == dayDate.day;

              return GestureDetector(
                onTap: () {
                  if (isSelected) {
                    filterNotifier.state = filterState.copyWith(clearSelectedDate: true);
                  } else {
                    filterNotifier.state = filterState.copyWith(selectedDate: dayDate);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary.withAlpha(40)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: theme.colorScheme.primary, width: 1.5)
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontWeight: hasEntry ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? theme.colorScheme.primary : theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                      if (hasEntry)
                        Positioned(
                          bottom: 2,
                          child: Container(
                            height: 4,
                            width: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? theme.colorScheme.primary : theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _formatMonthName(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
