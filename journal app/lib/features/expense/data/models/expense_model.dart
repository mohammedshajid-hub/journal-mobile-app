import 'package:uuid/uuid.dart';

class ExpenseModel {
  final String id;
  final double amount;
  final String category;
  final String note;
  final DateTime date;
  final String paymentMethod;

  ExpenseModel({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.paymentMethod,
  });

  factory ExpenseModel.create({
    required double amount,
    required String category,
    required String note,
    required DateTime date,
    required String paymentMethod,
  }) {
    return ExpenseModel(
      id: const Uuid().v4(),
      amount: amount,
      category: category,
      note: note,
      date: date,
      paymentMethod: paymentMethod,
    );
  }

  ExpenseModel copyWith({
    double? amount,
    String? category,
    String? note,
    DateTime? date,
    String? paymentMethod,
  }) {
    return ExpenseModel(
      id: id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod,
    };
  }

  factory ExpenseModel.fromMap(Map<dynamic, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      note: map['note'] ?? '',
      date: DateTime.parse(map['date'] as String),
      paymentMethod: map['paymentMethod'] ?? 'Cash',
    );
  }
}
