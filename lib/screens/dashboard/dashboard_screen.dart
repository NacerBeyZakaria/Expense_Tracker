import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/categories.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/helpers.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/expense_card.dart';
import '../expenses/add_expense_screen.dart';
import '../expenses/edit_expense_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.dashboard)),
      body: RefreshIndicator(
        onRefresh: () => context.read<ExpenseProvider>().loadExpenses(),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryGrid(context, provider),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.recentExpenses,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (provider.recentExpenses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(AppStrings.noExpensesFound, style: TextStyle(color: Colors.grey.shade600)),
                      ),
                    )
                  else
                    ...provider.recentExpenses.map(
                      (expense) => ExpenseCard(
                        expense: expense,
                        onEdit: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EditExpenseScreen(expense: expense)),
                        ),
                        onDelete: () async {
                          if (expense.id != null) {
                            await context.read<ExpenseProvider>().deleteExpense(expense.id!);
                          }
                        },
                      ),
                    ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryGrid(BuildContext context, ExpenseProvider provider) {
    final highest = provider.highestExpense;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        _StatCard(
          label: AppStrings.totalExpenses,
          value: AppHelpers.formatCurrency(provider.totalExpenses),
          icon: Icons.account_balance_wallet,
          color: Theme.of(context).colorScheme.primary,
        ),
        _StatCard(
          label: AppStrings.thisMonth,
          value: AppHelpers.formatCurrency(provider.thisMonthTotal),
          icon: Icons.calendar_month,
          color: Colors.teal,
        ),
        _StatCard(
          label: AppStrings.highestExpense,
          value: highest != null ? AppHelpers.formatCurrency(highest.amount) : '—',
          icon: Icons.trending_up,
          color: Colors.orange,
        ),
        _StatCard(
          label: 'Categories',
          value: '${AppCategories.all.length}',
          icon: Icons.category,
          color: Colors.purple,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}