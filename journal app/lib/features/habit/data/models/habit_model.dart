import 'package:uuid/uuid.dart';

class HabitModel {
  final String id;
  final String name;
  final String description;
  final int colorValue;
  final String iconName;
  final int dailyTarget;
  final DateTime createdAt;
  final Map<String, int> history; // "YYYY-MM-DD" -> progress count

  HabitModel({
    required this.id,
    required this.name,
    required this.description,
    required this.colorValue,
    required this.iconName,
    required this.dailyTarget,
    required this.createdAt,
    required this.history,
  });

  factory HabitModel.create({
    required String name,
    required String description,
    required int colorValue,
    required String iconName,
    required int dailyTarget,
  }) {
    return HabitModel(
      id: const Uuid().v4(),
      name: name,
      description: description,
      colorValue: colorValue,
      iconName: iconName,
      dailyTarget: dailyTarget,
      createdAt: DateTime.now(),
      history: const {},
    );
  }

  HabitModel copyWith({
    String? name,
    String? description,
    int? colorValue,
    String? iconName,
    int? dailyTarget,
    DateTime? createdAt,
    Map<String, int>? history,
  }) {
    return HabitModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      dailyTarget: dailyTarget ?? this.dailyTarget,
      createdAt: createdAt ?? this.createdAt,
      history: history ?? Map<String, int>.from(this.history),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'colorValue': colorValue,
      'iconName': iconName,
      'dailyTarget': dailyTarget,
      'createdAt': createdAt.toIso8601String(),
      'history': history,
    };
  }

  factory HabitModel.fromMap(Map<dynamic, dynamic> map) {
    return HabitModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] ?? '',
      colorValue: map['colorValue'] as int,
      iconName: map['iconName'] ?? 'check',
      dailyTarget: map['dailyTarget'] ?? 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      history: Map<String, int>.from(map['history'] ?? {}),
    );
  }
}
