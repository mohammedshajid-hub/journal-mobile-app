import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:office_life_tracker/core/widgets/custom_button.dart';
import 'package:office_life_tracker/features/journal/data/models/journal_model.dart';
import 'package:office_life_tracker/features/journal/presentation/providers/journal_provider.dart';
import 'package:office_life_tracker/features/journal/presentation/screens/journal_list_screen.dart'; // mood config

class JournalEntryScreen extends ConsumerStatefulWidget {
  final JournalModel? entry;

  const JournalEntryScreen({super.key, this.entry});

  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedMood = 'Normal';
  DateTime _selectedDate = DateTime.now();
  bool _isChanged = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _titleController.text = widget.entry!.title;
      _contentController.text = widget.entry!.content;
      _selectedMood = widget.entry!.mood;
      _selectedDate = widget.entry!.date;
    }

    _titleController.addListener(_markChanged);
    _contentController.addListener(_markChanged);
  }

  void _markChanged() {
    if (!_isChanged) {
      setState(() {
        _isChanged = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    if (!_isChanged) return true;
    final theme = Theme.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Discard Changes?'),
          content: const Text('You have unsaved changes. Are you sure you want to discard them?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.entry != null;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEdit ? 'Edit Entry' : 'New Entry'),
          actions: [
            if (isEdit)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: _confirmDelete,
              ),
            IconButton(
              icon: const Icon(Icons.check, size: 28),
              onPressed: _saveEntry,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date picker row
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedDate = picked;
                      _isChanged = true;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withAlpha(100)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Mood Picker Header
              Text(
                'How are you feeling today?',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Mood Selectable Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: moodEmojis.entries.map((entry) {
                  final moodName = entry.key;
                  final emoji = entry.value;
                  final isSelected = _selectedMood == moodName;
                  final moodColor = moodColors[moodName] ?? Colors.blue;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedMood = moodName;
                        _isChanged = true;
                      });
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? moodColor : Colors.grey.withAlpha(20),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: theme.textTheme.bodyLarge?.color ?? Colors.black, width: 2.5)
                                : null,
                          ),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          moodName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? moodColor : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Title input
              TextField(
                controller: _titleController,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: 'Title of your day...',
                  border: InputBorder.none,
                ),
              ),
              const Divider(),
              const SizedBox(height: 8),

              // Content input
              TextField(
                controller: _contentController,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                style: theme.textTheme.bodyLarge,
                decoration: const InputDecoration(
                  hintText: 'Start writing about your office life, learnings, or thoughts...',
                  border: InputBorder.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveEntry() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write some content before saving')),
      );
      return;
    }

    if (widget.entry == null) {
      ref.read(journalListProvider.notifier).addEntry(
            title: title,
            content: content,
            mood: _selectedMood,
            date: _selectedDate,
          );
    } else {
      final updated = widget.entry!.copyWith(
        title: title,
        content: content,
        mood: _selectedMood,
        date: _selectedDate,
      );
      ref.read(journalListProvider.notifier).updateEntry(updated);
    }

    setState(() {
      _isChanged = false; // reset flag
    });

    Navigator.pop(context);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Journal Entry'),
          content: const Text('Are you sure you want to delete this entry? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (widget.entry != null) {
                  ref.read(journalListProvider.notifier).deleteEntry(widget.entry!.id);
                }
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // return to list screen
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
