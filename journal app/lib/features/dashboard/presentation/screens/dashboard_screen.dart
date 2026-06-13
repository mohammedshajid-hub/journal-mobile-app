import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/features/habit/presentation/providers/habit_provider.dart';
import 'package:office_life_tracker/features/expense/presentation/providers/expense_provider.dart';
import 'package:office_life_tracker/features/journal/presentation/providers/journal_provider.dart';
import 'package:office_life_tracker/features/journal/presentation/screens/journal_entry_screen.dart';
import 'package:office_life_tracker/features/journal/presentation/screens/journal_list_screen.dart'; // mood mapping
import 'package:office_life_tracker/features/habit/presentation/screens/habit_list_screen.dart'; // habitIcons

// Global provider to control bottom navigation tab indexing
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final habitNotifier = ref.read(habitListProvider.notifier);
    
    final expensesNotifier = ref.watch(expenseListProvider.notifier);
    ref.watch(expenseListProvider); // Trigger rebuild on changes
    
    final journalNotifier = ref.watch(journalListProvider.notifier);
    final journalEntries = ref.watch(journalListProvider); // Rebuild on changes
    
    final theme = Theme.of(context);

    // Compute variables
    final todayStr = DateFormat('EEEE, MMMM d').format(DateTime.now());
    
    final habitsTotal = habits.length;
    final habitsCompleted = habitNotifier.getCompletedHabitsCountToday();
    final habitCompletionPercent = habitsTotal > 0 ? (habitsCompleted / habitsTotal) : 0.0;

    final todaySpent = expensesNotifier.getTodayExpensesTotal();
    final monthSpent = expensesNotifier.getMonthExpensesTotal();

    final todayJournal = journalNotifier.getTodayEntry();
    final hasJournalToday = todayJournal != null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Office Life Tracker',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        todayStr,
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withAlpha(30),
                    child: Icon(Icons.person_outline, color: theme.colorScheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Statistics Grid
              Text(
                'Today at a Glance',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  // Habits Card
                  _buildDashboardStatCard(
                    theme: theme,
                    title: 'Habits',
                    value: '$habitsCompleted/$habitsTotal',
                    subtitle: 'Completed Today',
                    icon: Icons.check_circle_outline,
                    iconColor: theme.colorScheme.primary,
                    bgColor: theme.colorScheme.primary.withAlpha(15),
                    onTap: () => ref.read(bottomNavIndexProvider.notifier).state = 1,
                  ),
                  // Expenses Card
                  _buildDashboardStatCard(
                    theme: theme,
                    title: 'Expenses',
                    value: '\$${todaySpent.toStringAsFixed(2)}',
                    subtitle: 'Spent Today',
                    icon: Icons.monetization_on_outlined,
                    iconColor: theme.colorScheme.secondary,
                    bgColor: theme.colorScheme.secondary.withAlpha(15),
                    onTap: () => ref.read(bottomNavIndexProvider.notifier).state = 2,
                  ),
                  // Journal Status Card
                  _buildDashboardStatCard(
                    theme: theme,
                    title: 'Journal',
                    value: hasJournalToday ? 'Logged' : 'Empty',
                    subtitle: hasJournalToday
                        ? '${moodEmojis[todayJournal.mood]} Feeling ${todayJournal.mood}'
                        : 'Tap to write',
                    icon: hasJournalToday ? Icons.book : Icons.edit_note_outlined,
                    iconColor: hasJournalToday ? (moodColors[todayJournal.mood] ?? Colors.green) : Colors.grey,
                    bgColor: hasJournalToday
                        ? (moodColors[todayJournal.mood] ?? Colors.green).withAlpha(15)
                        : Colors.grey.withAlpha(15),
                    onTap: () {
                      if (hasJournalToday) {
                        ref.read(bottomNavIndexProvider.notifier).state = 3;
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const JournalEntryScreen()),
                        );
                      }
                    },
                  ),
                  // Monthly Budget summary
                  _buildDashboardStatCard(
                    theme: theme,
                    title: 'Month Total',
                    value: '\$${monthSpent.toStringAsFixed(2)}',
                    subtitle: 'Spent in ${DateFormat('MMMM').format(DateTime.now())}',
                    icon: Icons.calendar_month_outlined,
                    iconColor: Colors.deepOrange,
                    bgColor: Colors.deepOrange.withAlpha(15),
                    onTap: () => ref.read(bottomNavIndexProvider.notifier).state = 4, // Analytics/Reports
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Action Section
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildQuickActionButton(
                    theme: theme,
                    icon: Icons.add_shopping_cart,
                    label: 'Add Expense',
                    onTap: () => ref.read(bottomNavIndexProvider.notifier).state = 2,
                  ),
                  _buildQuickActionButton(
                    theme: theme,
                    icon: Icons.add_task,
                    label: 'New Habit',
                    onTap: () => ref.read(bottomNavIndexProvider.notifier).state = 1,
                  ),
                  _buildQuickActionButton(
                    theme: theme,
                    icon: Icons.rate_review_outlined,
                    label: 'Write Journal',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const JournalEntryScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Today's Habits focus list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Habits Focus",
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => ref.read(bottomNavIndexProvider.notifier).state = 1,
                    child: const Text('View All'),
                  ),
                ],
              ),
              if (habits.isEmpty)
                CustomCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Column(
                        children: [
                          Icon(Icons.checklist, size: 48, color: Colors.grey.withAlpha(100)),
                          const SizedBox(height: 12),
                          const Text(
                            'No habits tracked yet',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tap View All to create your first habit.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: habits.length > 3 ? 3 : habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    final todayKey = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
                    final progress = habit.history[todayKey] ?? 0;
                    final isCompleted = progress >= habit.dailyTarget;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: CustomCard(
                        child: Row(
                          children: [
                            Icon(
                              habitIcons[habit.iconName] ?? Icons.check_circle_outline,
                              color: Color(habit.colorValue),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    habit.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                                      color: isCompleted ? Colors.grey : null,
                                    ),
                                  ),
                                  Text(
                                    'Daily target: $progress/${habit.dailyTarget}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: Color(habit.colorValue),
                              ),
                              onPressed: () {
                                habitNotifier.incrementProgress(habit.id, DateTime.now());
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardStatCard({
    required ThemeData theme,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      backgroundColor: bgColor,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: iconColor.withAlpha(220),
                ),
              ),
              Icon(icon, color: iconColor, size: 22),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withAlpha(160),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required ThemeData theme,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.light ? Colors.white : theme.cardColor,
            border: Border.all(
              color: theme.brightness == Brightness.light ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
