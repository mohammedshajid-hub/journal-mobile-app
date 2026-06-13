import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/core/widgets/custom_button.dart';
import 'package:office_life_tracker/features/habit/data/models/habit_model.dart';
import 'package:office_life_tracker/features/habit/presentation/providers/habit_provider.dart';
import 'package:office_life_tracker/features/habit/presentation/screens/habit_detail_screen.dart';
import 'package:office_life_tracker/features/settings/presentation/screens/settings_screen.dart';

const Map<String, IconData> habitIcons = {
  'check': Icons.check_circle_outline,
  'work': Icons.work_outlined,
  'book': Icons.menu_book,
  'gym': Icons.fitness_center,
  'water': Icons.local_drink,
  'sleep': Icons.bedtime_outlined,
  'code': Icons.code,
  'heart': Icons.favorite_border,
  'dollar': Icons.monetization_on_outlined,
  'food': Icons.restaurant_menu,
};

const List<Color> habitColors = [
  Color(0xFF6366F1), // Indigo
  Color(0xFF14B8A6), // Teal
  Color(0xFFF43F5E), // Rose
  Color(0xFFF59E0B), // Amber
  Color(0xFF10B981), // Emerald
  Color(0xFF3B82F6), // Blue
  Color(0xFF8B5CF6), // Purple
  Color(0xFFEC4899), // Pink
];

class HabitListScreen extends ConsumerWidget {
  const HabitListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final notifier = ref.read(habitListProvider.notifier);
    final theme = Theme.of(context);

    final totalHabits = habits.length;
    final completedToday = notifier.getCompletedHabitsCountToday();
    final todayCompletionRate = totalHabits > 0 ? completedToday / totalHabits : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        actions: [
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
      body: CustomScrollView(
        slivers: [
          // Header Stats Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: CustomCard(
                backgroundColor: theme.colorScheme.primary.withAlpha(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Progress",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "$completedToday of $totalHabits habits completed",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyMedium?.color?.withAlpha(180),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 60,
                          width: 60,
                          child: CircularProgressIndicator(
                            value: todayCompletionRate,
                            strokeWidth: 6,
                            backgroundColor: theme.colorScheme.primary.withAlpha(30),
                            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                          ),
                        ),
                        Text(
                          "${(todayCompletionRate * 100).toInt()}%",
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Habit List
          if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.star_outline,
                      size: 64,
                      color: theme.colorScheme.secondary.withAlpha(120),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No habits set up yet',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create habits to build consistency!',
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Add Habit',
                      icon: Icons.add,
                      onPressed: () => _showAddEditHabitDialog(context, ref),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final habit = habits[index];
                    final currentStreak = notifier.calculateCurrentStreak(habit);
                    final todayKey = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
                    final todayProgress = habit.history[todayKey] ?? 0;
                    final isCompleted = todayProgress >= habit.dailyTarget;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: CustomCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HabitDetailScreen(habitId: habit.id),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            // Habit Icon with background color
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(habit.colorValue).withAlpha(30),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                habitIcons[habit.iconName] ?? Icons.check_circle_outline,
                                color: Color(habit.colorValue),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Habit Text Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    habit.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                                      color: isCompleted
                                          ? theme.textTheme.bodyMedium?.color?.withAlpha(100)
                                          : theme.textTheme.titleMedium?.color,
                                    ),
                                  ),
                                  if (habit.description.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      habit.description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.textTheme.bodySmall?.color?.withAlpha(150),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      if (currentStreak > 0) ...[
                                        Icon(Icons.local_fire_department, size: 14, color: Colors.orange[800]),
                                        const SizedBox(width: 2),
                                        Text(
                                          "$currentStreak day streak",
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: Colors.orange[900],
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                      ],
                                      Text(
                                        "Target: $todayProgress/${habit.dailyTarget}",
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: isCompleted ? theme.colorScheme.secondary : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Checkmark/Tap Button
                            IconButton(
                              icon: Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted
                                      ? Color(habit.colorValue)
                                      : Color(habit.colorValue).withAlpha(20),
                                  border: Border.all(
                                    color: Color(habit.colorValue),
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: 18,
                                  color: isCompleted ? Colors.white : Color(habit.colorValue),
                                ),
                              ),
                              onPressed: () {
                                notifier.incrementProgress(habit.id, DateTime.now());
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: habits.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: habits.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _showAddEditHabitDialog(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showAddEditHabitDialog(BuildContext context, WidgetRef ref, {HabitModel? habit}) {
    final nameController = TextEditingController(text: habit?.name);
    final descController = TextEditingController(text: habit?.description);
    final targetController = TextEditingController(text: habit?.dailyTarget.toString() ?? '1');
    int selectedColorValue = habit?.colorValue ?? habitColors[0].value;
    String selectedIconName = habit?.iconName ?? habitIcons.keys.first;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            return AlertDialog(
              title: Text(habit == null ? 'New Habit' : 'Edit Habit'),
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
                          hintText: 'e.g. Drink water, Read',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'e.g. 2 liters per day',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: targetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Daily Target (Times) *',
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

                    if (habit == null) {
                      ref.read(habitListProvider.notifier).addHabit(
                            name: name,
                            description: desc,
                            colorValue: selectedColorValue,
                            iconName: selectedIconName,
                            dailyTarget: target,
                          );
                    } else {
                      final updated = habit.copyWith(
                        name: name,
                        description: desc,
                        colorValue: selectedColorValue,
                        iconName: selectedIconName,
                        dailyTarget: target,
                      );
                      ref.read(habitListProvider.notifier).updateHabit(updated);
                    }
                    Navigator.pop(context);
                  },
                  child: Text(habit == null ? 'Create' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
