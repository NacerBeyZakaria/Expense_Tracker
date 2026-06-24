import 'package:flutter/foundation.dart';
import '../core/utils/helpers.dart';
import '../models/expense.dart';
import '../services/database_service.dart';

/// Central state holder for everything expense-related.
///
/// All mutating methods now:
///  - Rethrow exceptions so the UI layer (expense_form.dart) can catch them
///    and show an error message instead of silently hanging.
///  - Use try/finally in loadExpenses() to guarantee _isLoading is reset.
class ExpenseProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _selectedCategory;

  List<Expense> get expenses => _filteredExpenses();
  List<Expense> get allExpenses => List.unmodifiable(_expenses);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();
    try {
      _expenses = await _dbService.getAllExpenses();
      debugPrint('[Provider] Loaded ${_expenses.length} expense(s).');
    } catch (e, stack) {
      debugPrint('[Provider] loadExpenses error: $e\n$stack');
      // Leave _expenses as-is so the UI doesn't go blank on transient errors.
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Inserts [expense] and refreshes the list.
  /// Throws on failure — callers must catch and handle.
  Future<void> addExpense(Expense expense) async {
    debugPrint('[Provider] addExpense: ${expense.title}');
    await _dbService.insertExpense(expense);
    await loadExpenses();
  }

  /// Updates [expense] and refreshes the list.
  /// Throws on failure — callers must catch and handle.
  Future<void> editExpense(Expense expense) async {
    debugPrint('[Provider] editExpense: id=${expense.id}');
    await _dbService.updateExpense(expense);
    await loadExpenses();
  }

  /// Deletes the expense with the given [id] and refreshes the list.
  /// Throws on failure — callers must catch and handle.
  Future<void> deleteExpense(int id) async {
    debugPrint('[Provider] deleteExpense: id=$id');
    await _dbService.deleteExpense(id);
    await loadExpenses();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<Expense> _filteredExpenses() {
    var result = _expenses;

    if (_selectedCategory != null) {
      result = result.where((e) => e.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result
          .where((e) =>
              e.title.toLowerCase().contains(query) ||
              e.note.toLowerCase().contains(query) ||
              e.category.toLowerCase().contains(query))
          .toList();
    }

    return result;
  }

  // ---- Derived statistics --------------------------------------------------

  double get totalExpenses => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get thisMonthTotal => _expenses
      .where((e) => AppHelpers.isCurrentMonth(e.date))
      .fold(0.0, (sum, e) => sum + e.amount);

  Expense? get highestExpense {
    if (_expenses.isEmpty) return null;
    return _expenses.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  List<Expense> get recentExpenses {
    final sorted = List<Expense>.from(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  Map<String, double> get totalsByCategory {
    final Map<String, double> totals = {};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  Map<String, double> get monthlyTotals {
    final Map<String, double> totals = {};
    for (final e in _expenses) {
      final key = AppHelpers.formatMonth(e.date);
      totals[key] = (totals[key] ?? 0) + e.amount;
    }
    return totals;
  }

  String? get biggestCategory {
    final totals = totalsByCategory;
    if (totals.isEmpty) return null;
    return totals.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
}
