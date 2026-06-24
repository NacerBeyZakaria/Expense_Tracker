/// Core data model representing a single expense entry.
class Expense {
  final int? id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String note;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
  });

  /// Returns a copy of this expense with the given fields replaced.
  Expense copyWith({
    int? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  /// Converts this expense into a map suitable for SQLite storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  /// Builds an [Expense] from a SQLite row map.
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      note: map['note'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
    );
  }

  /// JSON serialization support (reuses the same shape as [toMap]).
  Map<String, dynamic> toJson() => toMap();

  factory Expense.fromJson(Map<String, dynamic> json) => Expense.fromMap(json);

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, category: $category, date: $date)';
}
