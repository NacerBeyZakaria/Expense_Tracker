import 'package:flutter/material.dart';
import '../../core/constants/strings.dart';
import '../../widgets/expense_form.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addExpense)),
      body: const ExpenseForm(),
    );
  }
}
