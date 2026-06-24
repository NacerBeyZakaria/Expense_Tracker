import 'package:flutter/material.dart';
import '../core/constants/categories.dart';
import '../core/utils/helpers.dart';
import '../models/expense.dart';

/// A card row displaying a single expense: category icon, title, date,
/// amount, and an overflow menu with Edit / Delete actions. Tapping the
/// card itself also triggers edit, mirroring common list-item UX.
class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final category = AppCategories.getByName(expense.category);

    return Card(
      child: ListTile(
        onTap: onEdit,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: category.color.withOpacity(0.15),
          child: Icon(category.icon, color: category.color),
        ),
        title: Text(expense.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${expense.category} • ${AppHelpers.formatDate(expense.date)}',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppHelpers.formatCurrency(expense.amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
