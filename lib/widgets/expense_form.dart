import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/categories.dart';
import '../core/constants/strings.dart';
import '../core/utils/helpers.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import 'custom_button.dart';

/// Shared form body for creating and editing expenses. AddExpenseScreen and
/// EditExpenseScreen both wrap this widget in a Scaffold/AppBar so all
/// validation and save logic lives in exactly one place.
class ExpenseForm extends StatefulWidget {
  final Expense? existingExpense;

  const ExpenseForm({super.key, this.existingExpense});

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _selectedCategory;
  late DateTime _selectedDate;

  // BUG FIX: _isSaving is now ALWAYS reset in the finally block of _save(),
  // regardless of whether the operation succeeds, fails, or throws.
  bool _isSaving = false;

  bool get isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingExpense;
    _titleController = TextEditingController(text: e?.title ?? '');
    _amountController =
        TextEditingController(text: e != null ? e.amount.toStringAsFixed(2) : '');
    _noteController = TextEditingController(text: e?.note ?? '');
    _selectedCategory = e?.category ?? AppCategories.all.first.name;
    _selectedDate = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Read provider before any await — context may change after suspension.
    final provider = context.read<ExpenseProvider>();

    setState(() => _isSaving = true);
    debugPrint('[Form] Save pressed — isEditing=$isEditing');

    try {
      final expense = Expense(
        id: widget.existingExpense?.id,
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        category: _selectedCategory,
        date: _selectedDate,
        note: _noteController.text.trim(),
      );

      debugPrint('[Form] Calling ${isEditing ? "editExpense" : "addExpense"}…');

      if (isEditing) {
        await provider.editExpense(expense);
      } else {
        await provider.addExpense(expense);
      }

      debugPrint('[Form] Save succeeded.');

      // Only navigate away on success.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? AppStrings.expenseUpdated : AppStrings.expenseAdded),
          backgroundColor: Colors.green.shade700,
        ),
      );
      Navigator.of(context).pop();

    } catch (e, stackTrace) {
      // Show the error to the user instead of silently hanging.
      debugPrint('[Form] Save FAILED: $e');
      debugPrint(stackTrace.toString());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save expense: $e'),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      // CRITICAL FIX: this always runs — spinner is ALWAYS stopped.
      // Before this fix, a hang or exception left _isSaving = true forever.
      if (mounted) setState(() => _isSaving = false);
      debugPrint('[Form] _isSaving reset to false.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: AppStrings.title),
            textCapitalization: TextCapitalization.sentences,
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? AppStrings.titleRequired : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amountController,
            decoration: const InputDecoration(labelText: AppStrings.amount, prefixText: '\$ '),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return AppStrings.amountRequired;
              final parsed = double.tryParse(value.trim());
              if (parsed == null || parsed <= 0) return AppStrings.amountInvalid;
              return null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(labelText: AppStrings.category),
            items: AppCategories.all
                .map((c) => DropdownMenuItem(
                      value: c.name,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 18, color: c.color),
                          const SizedBox(width: 10),
                          Text(c.name),
                        ],
                      ),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedCategory = value);
            },
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: const InputDecoration(labelText: AppStrings.date),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppHelpers.formatDate(_selectedDate)),
                  const Icon(Icons.calendar_today, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: AppStrings.note),
            maxLines: 3,
          ),
          const SizedBox(height: 28),
          CustomButton(
            label: AppStrings.save,
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _save,
          ),
          const SizedBox(height: 12),
          CustomButton(
            label: AppStrings.cancel,
            type: ButtonStyleType.secondary,
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
