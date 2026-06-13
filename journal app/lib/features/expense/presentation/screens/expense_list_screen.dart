import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:office_life_tracker/core/widgets/custom_card.dart';
import 'package:office_life_tracker/core/widgets/custom_button.dart';
import 'package:office_life_tracker/features/expense/data/models/expense_model.dart';
import 'package:office_life_tracker/features/expense/presentation/providers/expense_provider.dart';
import 'package:office_life_tracker/features/settings/presentation/screens/settings_screen.dart';

// Category Configs
const Map<String, IconData> categoryIcons = {
  'Food': Icons.restaurant,
  'Transport': Icons.directions_car,
  'Office': Icons.work,
  'Shopping': Icons.shopping_bag,
  'Bills': Icons.receipt_long,
  'Education': Icons.school,
  'Health': Icons.medical_services,
  'Entertainment': Icons.movie,
  'Other': Icons.more_horiz,
};

const Map<String, Color> categoryColors = {
  'Food': Color(0xFFF43F5E), // Rose
  'Transport': Color(0xFF3B82F6), // Blue
  'Office': Color(0xFF8B5CF6), // Purple
  'Shopping': Color(0xFFEC4899), // Pink
  'Bills': Color(0xFFF59E0B), // Amber
  'Education': Color(0xFF6366F1), // Indigo
  'Health': Color(0xFF10B981), // Emerald
  'Entertainment': Color(0xFF06B6D4), // Cyan
  'Other': Color(0xFF64748B), // Slate
};

const List<String> expenseCategories = [
  'Food', 'Transport', 'Office', 'Shopping', 'Bills',
  'Education', 'Health', 'Entertainment', 'Other'
];

const List<String> paymentMethods = ['Cash', 'Card', 'Mobile Pay', 'Bank Transfer', 'Other'];

class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredExpenses = ref.watch(filteredExpensesProvider);
    final allExpensesNotifier = ref.read(expenseListProvider.notifier);
    final filterState = ref.watch(expenseFilterProvider);
    final filterNotifier = ref.read(expenseFilterProvider.notifier);
    final theme = Theme.of(context);

    final totalMonth = allExpensesNotifier.getMonthExpensesTotal();
    final totalToday = allExpensesNotifier.getTodayExpensesTotal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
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
      body: Column(
        children: [
          // Total Summary Panel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: CustomCard(
                    backgroundColor: theme.colorScheme.primary.withAlpha(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'This Month',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${totalMonth.toStringAsFixed(2)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomCard(
                    backgroundColor: theme.colorScheme.secondary.withAlpha(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Spending",
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${totalToday.toStringAsFixed(2)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search and Date Filter Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) {
                      filterNotifier.state = filterState.copyWith(searchQuery: val);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search expenses...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      contentPadding: const EdgeInsets.all(10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Date filter dropdown or dialog trigger
                Theme(
                  data: theme.copyWith(cardColor: theme.cardTheme.color),
                  child: PopupMenuButton<String>(
                    initialValue: filterState.dateFilterType,
                    icon: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withAlpha(100)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.calendar_month, size: 20),
                    ),
                    onSelected: (val) async {
                      if (val == 'Custom') {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          filterNotifier.state = filterState.copyWith(
                            dateFilterType: 'Custom',
                            customDateRange: picked,
                          );
                        }
                      } else {
                        filterNotifier.state = filterState.copyWith(
                          dateFilterType: val,
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'All', child: Text('All Time')),
                      const PopupMenuItem(value: 'Today', child: Text('Today')),
                      const PopupMenuItem(value: 'Yesterday', child: Text('Yesterday')),
                      const PopupMenuItem(value: 'Week', child: Text('Last 7 Days')),
                      const PopupMenuItem(value: 'Month', child: Text('This Month')),
                      const PopupMenuItem(value: 'Custom', child: Text('Custom Range...')),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Horizontal Category Chip Filter list
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: expenseCategories.length + 1,
              itemBuilder: (context, index) {
                final category = index == 0 ? 'All' : expenseCategories[index - 1];
                final isSelected = filterState.category == category;
                final chipColor = category == 'All'
                    ? theme.colorScheme.primary
                    : (categoryColors[category] ?? Colors.grey);

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      filterNotifier.state = filterState.copyWith(
                        category: category,
                      );
                    },
                    selectedColor: chipColor.withAlpha(50),
                    checkmarkColor: chipColor,
                    labelStyle: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? chipColor : theme.textTheme.bodyMedium?.color,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? chipColor : Colors.grey.withAlpha(100),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Date custom range indicator if active
          if (filterState.dateFilterType == 'Custom' && filterState.customDateRange != null)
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
                      'Range: ${DateFormat('MMM d').format(filterState.customDateRange!.start)} - ${DateFormat('MMM d, yyyy').format(filterState.customDateRange!.end)}',
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        filterNotifier.state = filterState.copyWith(dateFilterType: 'All');
                      },
                      child: Icon(Icons.close, size: 14, color: theme.colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ),

          // Expense List
          Expanded(
            child: filteredExpenses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.money_off, size: 64, color: Colors.grey.withAlpha(120)),
                        const SizedBox(height: 16),
                        Text(
                          'No expenses found',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Change filters or add a new expense',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredExpenses.length,
                    itemBuilder: (context, index) {
                      final expense = filteredExpenses[index];
                      final dateStr = DateFormat('MMM d, yyyy').format(expense.date);
                      final categoryColor = categoryColors[expense.category] ?? Colors.grey;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: CustomCard(
                          onTap: () => _showAddEditExpenseDialog(context, ref, expense: expense),
                          child: Row(
                            children: [
                              // Icon
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: categoryColor.withAlpha(20),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  categoryIcons[expense.category] ?? Icons.more_horiz,
                                  color: categoryColor,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Note & Category
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      expense.note.isEmpty ? expense.category : expense.note,
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          expense.category,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: categoryColor,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '•',
                                          style: TextStyle(color: Colors.grey[400]),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          expense.paymentMethod,
                                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Amount & Date
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '-\$${expense.amount.toStringAsFixed(2)}',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red[800],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    dateStr,
                                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                                  ),
                                ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditExpenseDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddEditExpenseDialog(BuildContext context, WidgetRef ref, {ExpenseModel? expense}) {
    final amountController = TextEditingController(text: expense?.amount.toString());
    final noteController = TextEditingController(text: expense?.note);
    String selectedCategory = expense?.category ?? expenseCategories[0];
    String selectedPaymentMethod = expense?.paymentMethod ?? paymentMethods[0];
    DateTime selectedDate = expense?.date ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(expense == null ? 'Add Expense' : 'Edit Expense'),
                  if (expense != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        ref.read(expenseListProvider.notifier).deleteExpense(expense.id);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: double.maxFinite,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Amount Input
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          prefixText: '\$ ',
                          helperText: 'Amount',
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Category Selector Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: expenseCategories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(categoryIcons[cat] ?? Icons.more_horiz, color: categoryColors[cat]),
                                const SizedBox(width: 8),
                                Text(cat),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => selectedCategory = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      // Note input
                      TextField(
                        controller: noteController,
                        decoration: const InputDecoration(
                          labelText: 'Note',
                          hintText: 'e.g. Lunch with team',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Payment Method Selector
                      DropdownButtonFormField<String>(
                        value: selectedPaymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method',
                          border: OutlineInputBorder(),
                        ),
                        items: paymentMethods.map((method) {
                          return DropdownMenuItem(
                            value: method,
                            child: Text(method),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => selectedPaymentMethod = val);
                        },
                      ),
                      const SizedBox(height: 16),
                      // Date Selector Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.event, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('MMM d, yyyy').format(selectedDate),
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (picked != null) {
                                setState(() => selectedDate = picked);
                              }
                            },
                            child: const Text('Change Date'),
                          ),
                        ],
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
                    final amountText = amountController.text.trim();
                    final amount = double.tryParse(amountText);
                    final note = noteController.text.trim();

                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid amount')),
                      );
                      return;
                    }

                    if (expense == null) {
                      ref.read(expenseListProvider.notifier).addExpense(
                            amount: amount,
                            category: selectedCategory,
                            note: note,
                            date: selectedDate,
                            paymentMethod: selectedPaymentMethod,
                          );
                    } else {
                      final updated = expense.copyWith(
                        amount: amount,
                        category: selectedCategory,
                        note: note,
                        date: selectedDate,
                        paymentMethod: selectedPaymentMethod,
                      );
                      ref.read(expenseListProvider.notifier).updateExpense(updated);
                    }
                    Navigator.pop(context);
                  },
                  child: Text(expense == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
