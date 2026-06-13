import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/core/widgets/custom_button.dart';
import 'package:office_life_tracker/features/habit/data/models/habit_model.dart';
import 'package:office_life_tracker/features/habit/presentation/providers/habit_provider.dart';
import 'package:office_life_tracker/features/habit/presentation/screens/habit_list_screen.dart'; // For habitIcons & Colors

class HabitDetailScreen extends ConsumerStatefulWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  DateTime _focusedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitListProvider);
    final theme = Theme.of(context);

    // Find the current habit
    final habitIndex = habits.indexWhere((h) => h.id == widget.habitId);
    if (habitIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Habit Details')),
        body: const Center(child: Text('Habit not found or deleted.')),
      );
    }
    
    final habit = habits[habitIndex];
    final notifier = ref.read(habitListProvider.notifier);

    final currentStreak = notifier.calculateCurrentStreak(habit);
    final longestStreak = notifier.calculateLongestStreak(habit);
    final totalCompletions = habit.history.values.where((v) => v >= habit.dailyTarget).length;
    final completionRate = notifier.getCompletionRate(habit, 30) * 100;

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editHabit(context, habit),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, habit),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary card
              CustomCard(
                backgroundColor: Color(habit.colorValue).withAlpha(15),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(habit.colorValue).withAlpha(30),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        habitIcons[habit.iconName] ?? Icons.check_circle_outline,
                        color: Color(habit.colorValue),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (habit.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              habit.description,
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Statistics Grid
              Text(
                'Statistics',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildStatTile(
                    theme,
                    'Current Streak',
                    '$currentStreak days',
                    Icons.local_fire_department,
                    Colors.orange[800]!,
                  ),
                  _buildStatTile(
                    theme,
                    'Longest Streak',
                    '$longestStreak days',
                    Icons.military_tech_outlined,
                    Colors.amber[800]!,
                  ),
                  _buildStatTile(
                    theme,
                    'Total Completed',
                    '$totalCompletions times',
                    Icons.check_circle_outline,
                    Color(habit.colorValue),
                  ),
                  _buildStatTile(
                    theme,
                    'Last 30 Days',
                    '${completionRate.toStringAsFixed(0)}%',
                    Icons.analytics_outlined,
                    theme.colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Calendar Heatmap Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Calendar View',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () {
                          setState(() {
                            _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                          });
                        },
                      ),
                      Text(
                        _formatMonthName(_focusedMonth),
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          setState(() {
                            _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Custom Calendar Grid
              _buildCalendarGrid(habit, notifier),
              
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Tip: Tap any day on the calendar to toggle completion.',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(HabitModel habit, HabitNotifier notifier) {
    final theme = Theme.of(context);
    final daysInMonth = _getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstDayOffset = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday - 1; // 0=Mon, 6=Sun

    final weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return CustomCard(
      child: Column(
        children: [
          // Weekday header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdayLabels.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const Divider(height: 16),
          // Days grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth + firstDayOffset,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              if (index < firstDayOffset) {
                return const SizedBox.shrink();
              }

              final dayNum = index - firstDayOffset + 1;
              final dayDate = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
              final dateKey = "${dayDate.year}-${dayDate.month.toString().padLeft(2, '0')}-${dayDate.day.toString().padLeft(2, '0')}";
              
              final progress = habit.history[dateKey] ?? 0;
              final isCompleted = progress >= habit.dailyTarget;
              final hasSomeProgress = progress > 0 && !isCompleted;

              // Check if future date
              final isFuture = dayDate.isAfter(DateTime.now());

              return GestureDetector(
                onTap: isFuture
                    ? null
                    : () {
                        // Toggle completion
                        final newProgress = isCompleted ? 0 : habit.dailyTarget;
                        notifier.setProgress(habit.id, dayDate, newProgress);
                      },
                child: Container(
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Color(habit.colorValue)
                        : hasSomeProgress
                            ? Color(habit.colorValue).withAlpha(50)
                            : theme.brightness == Brightness.light
                                ? Colors.grey[100]
                                : Colors.grey[900],
                    shape: BoxShape.circle,
                    border: isToday(dayDate)
                        ? Border.all(color: theme.colorScheme.primary, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '$dayNum',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: isToday(dayDate) ? FontWeight.bold : FontWeight.normal,
                        color: isCompleted
                            ? Colors.white
                            : isFuture
                                ? Colors.grey.withAlpha(100)
                                : theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _formatMonthName(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  void _editHabit(BuildContext context, HabitModel habit) {
    // Show the dialog from the list screen using the same dialog code
    final nameController = TextEditingController(text: habit.name);
    final descController = TextEditingController(text: habit.description);
    final targetController = TextEditingController(text: habit.dailyTarget.toString());
    int selectedColorValue = habit.colorValue;
    String selectedIconName = habit.iconName;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            return AlertDialog(
              title: const Text('Edit Habit'),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: double.maxFinite,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Habit Name *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: targetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Daily Target *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Color Theme', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 44,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: habitColors.length,
                          itemBuilder: (context, index) {
                            final color = habitColors[index];
                            final isSelected = selectedColorValue == color.value;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedColorValue = color.value;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(color: theme.textTheme.bodyLarge?.color ?? Colors.black, width: 3)
                                      : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Icon', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: habitIcons.entries.map((entry) {
                          final isSelected = selectedIconName == entry.key;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedIconName = entry.key;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Color(selectedColorValue).withAlpha(40)
                                    : Colors.grey.withAlpha(20),
                                border: Border.all(
                                  color: isSelected ? Color(selectedColorValue) : Colors.transparent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                entry.value,
                                color: isSelected ? Color(selectedColorValue) : Colors.grey,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final desc = descController.text.trim();
                    final target = int.tryParse(targetController.text) ?? 1;

                    if (name.isEmpty || target <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter name and valid daily target')),
                      );
                      return;
                    }

                    final updated = habit.copyWith(
                      name: name,
                      description: desc,
                      colorValue: selectedColorValue,
                      iconName: selectedIconName,
                      dailyTarget: target,
                    );
                    ref.read(habitListProvider.notifier).updateHabit(updated);
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, HabitModel habit) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Habit'),
          content: Text('Are you sure you want to delete "${habit.name}"? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                ref.read(habitListProvider.notifier).deleteHabit(habit.id);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Return to list screen
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
