import 'package:flutter/material.dart';

/// A single expense category, paired with the icon and color used
/// to represent it throughout the UI (chips, cards, charts).
class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

/// Static registry of all supported expense categories.
class AppCategories {
  static const List<ExpenseCategory> all = [
    ExpenseCategory(name: 'Food', icon: Icons.restaurant, color: Color(0xFFFF7043)),
    ExpenseCategory(name: 'Transport', icon: Icons.directions_car, color: Color(0xFF42A5F5)),
    ExpenseCategory(name: 'Shopping', icon: Icons.shopping_bag, color: Color(0xFFAB47BC)),
    ExpenseCategory(name: 'Bills', icon: Icons.receipt_long, color: Color(0xFFFFCA28)),
    ExpenseCategory(name: 'Health', icon: Icons.favorite, color: Color(0xFFEF5350)),
    ExpenseCategory(name: 'Education', icon: Icons.school, color: Color(0xFF26A69A)),
    ExpenseCategory(name: 'Entertainment', icon: Icons.movie, color: Color(0xFF7E57C2)),
    ExpenseCategory(name: 'Travel', icon: Icons.flight, color: Color(0xFF29B6F6)),
    ExpenseCategory(name: 'Other', icon: Icons.category, color: Color(0xFF78909C)),
  ];

  /// Looks up a category by its name, falling back to "Other" if unknown.
  static ExpenseCategory getByName(String name) {
    return all.firstWhere(
      (c) => c.name == name,
      orElse: () => all.last,
    );
  }

  static List<String> get names => all.map((c) => c.name).toList();
}
