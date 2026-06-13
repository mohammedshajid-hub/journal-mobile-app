import 'package:uuid/uuid.dart';

class JournalModel {
  final String id;
  final String title;
  final String content;
  final String mood; // Excellent, Good, Normal, Bad, Stressed
  final DateTime date;

  JournalModel({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.date,
  });

  factory JournalModel.create({
    required String title,
    required String content,
    required String mood,
    required DateTime date,
  }) {
    return JournalModel(
      id: const Uuid().v4(),
      title: title,
      content: content,
      mood: mood,
      date: date,
    );
  }

  JournalModel copyWith({
    String? title,
    String? content,
    String? mood,
    DateTime? date,
  }) {
    return JournalModel(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'mood': mood,
      'date': date.toIso8601String(),
    };
  }

  factory JournalModel.fromMap(Map<dynamic, dynamic> map) {
    return JournalModel(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      mood: map['mood'] ?? 'Normal',
      date: DateTime.parse(map['date'] as String),
    );
  }
}
