import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/features/habit/presentation/providers/habit_provider.dart';
import 'package:office_life_tracker/features/expense/presentation/providers/expense_provider.dart';
import 'package:office_life_tracker/features/journal/presentation/providers/journal_provider.dart';
import 'package:office_life_tracker/features/expense/presentation/screens/expense_list_screen.dart'; // categoryColors & Icons
import 'package:office_life_tracker/features/settings/presentation/screens/settings_screen.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitListProvider);
    final habitNotifier = ref.read(habitListProvider.notifier);
    
    final expenses = ref.watch(expenseListProvider);
    
    final journalEntries = ref.watch(journalListProvider);
    final journalNotifier = ref.read(journalListProvider.notifier);
    
    final theme = Theme.of(context);

    // 1. Productivity Score Calculation
    int todayHabitsTotal = habits.length;
    int todayHabitsCompleted = habitNotifier.getCompletedHabitsCountToday();
    double habitScore = todayHabitsTotal > 0 ? (todayHabitsCompleted / todayHabitsTotal) * 40 : 0;
    
    bool hasJournalToday = journalNotifier.getTodayEntry() != null;
    double journalScore = hasJournalToday ? 30.0 : 0.0;

    int maxStreak = 0;
    for (final h in habits) {
      final s = habitNotifier.calculateCurrentStreak(h);
      if (s > maxStreak) maxStreak = s;
    }
    double streakScore = maxStreak > 0 ? (maxStreak > 10 ? 30.0 : maxStreak * 3.0) : 0.0;
    
    double productivityScore = habitScore + journalScore + streakScore;
    if (productivityScore > 100) productivityScore = 100;

    // 2. Category Expense Calculations
    final Map<String, double> categorySums = {};
    double totalExpensesSum = 0;
    for (final exp in expenses) {
      categorySums[exp.category] = (categorySums[exp.category] ?? 0) + exp.amount;
      totalExpensesSum += exp.amount;
    }

    // 3. Weekly Expense Calculations (Last 7 Days)
    final List<double> weeklyExpenseSums = List.filled(7, 0.0);
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final targetDate = now.subtract(Duration(days: 6 - i));
      for (final exp in expenses) {
        if (exp.date.year == targetDate.year &&
            exp.date.month == targetDate.month &&
            exp.date.day == targetDate.day) {
          weeklyExpenseSums[i] += exp.amount;
        }
      }
    }

    // 4. Weekly Habit Completion Calculations (Last 7 Days)
    final List<int> weeklyHabitsCompletions = List.filled(7, 0);
    for (int i = 0; i < 7; i++) {
      final targetDate = now.subtract(Duration(days: 6 - i));
      final dateKey = "${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}";
      int dayCount = 0;
      for (final h in habits) {
        if ((h.history[dateKey] ?? 0) >= h.dailyTarget) {
          dayCount++;
        }
      }
      weeklyHabitsCompletions[i] = dayCount;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Productivity Score circular progress
            CustomCard(
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        height: 80,
                        width: 80,
                        child: CircularProgressIndicator(
                          value: productivityScore / 100,
                          strokeWidth: 8,
                          backgroundColor: theme.colorScheme.primary.withAlpha(30),
                          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                        ),
                      ),
                      Text(
                        '${productivityScore.toInt()}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Productivity Score',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Based on completed habits, journal logging, and habit streaks.',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Streaks & Stats Panel
            Row(
              children: [
                Expanded(
                  child: _buildSimpleStat(
                    theme,
                    'Longest Streak',
                    '$maxStreak days',
                    Icons.local_fire_department,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSimpleStat(
                    theme,
                    'Journal Entries',
                    '${journalEntries.length} logged',
                    Icons.edit_note,
                    theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Expense Category Breakdowns (Pie Chart)
            Text(
              'Expenses by Category',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (expenses.isEmpty)
              _buildEmptyChartFallback(theme, 'No expense data yet')
            else
              CustomCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                          sections: categorySums.entries.map((entry) {
                            final double pct = totalExpensesSum > 0 ? (entry.value / totalExpensesSum) * 100 : 0;
                            final color = categoryColors[entry.key] ?? Colors.grey;
                            return PieChartSectionData(
                              color: color,
                              value: entry.value,
                              title: '${pct.toStringAsFixed(0)}%',
                              radius: 50,
                              titleStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Legend Grid
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: categorySums.entries.map((entry) {
                        final color = categoryColors[entry.key] ?? Colors.grey;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${entry.key} (\$${entry.value.toStringAsFixed(0)})',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Expense Weekly Trend (Bar Chart)
            Text(
              'Weekly Expense Trend',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (expenses.isEmpty)
              _buildEmptyChartFallback(theme, 'No expense trends yet')
            else
              CustomCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: weeklyExpenseSums.reduce((a, b) => a > b ? a : b) * 1.2,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final dayIdx = value.toInt();
                                  if (dayIdx < 0 || dayIdx >= 7) return const SizedBox.shrink();
                                  final date = now.subtract(Duration(days: 6 - dayIdx));
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      DateFormat('E').format(date).substring(0, 1),
                                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          barGroups: List.generate(7, (idx) {
                            return BarChartGroupData(
                              x: idx,
                              barRods: [
                                BarChartRodData(
                                  toY: weeklyExpenseSums[idx],
                                  color: theme.colorScheme.secondary,
                                  width: 14,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Last 7 Days Expense Log',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Weekly Habit Completion Trend (Bar Chart)
            Text(
              'Weekly Habit Completion',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (habits.isEmpty)
              _buildEmptyChartFallback(theme, 'No habits tracked yet')
            else
              CustomCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: todayHabitsTotal.toDouble() * 1.2,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final dayIdx = value.toInt();
                                  if (dayIdx < 0 || dayIdx >= 7) return const SizedBox.shrink();
                                  final date = now.subtract(Duration(days: 6 - dayIdx));
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      DateFormat('E').format(date).substring(0, 1),
                                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          barGroups: List.generate(7, (idx) {
                            return BarChartGroupData(
                              x: idx,
                              barRods: [
                                BarChartRodData(
                                  toY: weeklyHabitsCompletions[idx].toDouble(),
                                  color: theme.colorScheme.primary,
                                  width: 14,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Habits Completed (Last 7 Days)',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleStat(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChartFallback(ThemeData theme, String message) {
    return CustomCard(
      child: Container(
        height: 150,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.insert_chart_outlined, size: 48, color: Colors.grey.withAlpha(100)),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
