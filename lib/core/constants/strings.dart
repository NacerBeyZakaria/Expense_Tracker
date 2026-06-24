/// Centralized strings used across the app. Keeping copy in one
/// place makes future localization and wording changes painless.
class AppStrings {
  static const String appName = 'Expense Tracker';
  static const String appVersion = '1.0.0';

  // Navigation
  static const String dashboard = 'Dashboard';
  static const String expenses = 'Expenses';
  static const String statistics = 'Statistics';
  static const String settings = 'Settings';

  // Dashboard
  static const String totalExpenses = 'Total Expenses';
  static const String thisMonth = 'This Month';
  static const String highestExpense = 'Highest Expense';
  static const String recentExpenses = 'Recent Expenses';

  // Forms
  static const String addExpense = 'Add Expense';
  static const String editExpense = 'Edit Expense';
  static const String title = 'Title';
  static const String amount = 'Amount';
  static const String category = 'Category';
  static const String note = 'Note (optional)';
  static const String date = 'Date';
  static const String save = 'Save';
  static const String cancel = 'Cancel';

  // Validation
  static const String titleRequired = 'Title is required';
  static const String amountRequired = 'Amount is required';
  static const String amountInvalid = 'Enter a valid amount greater than 0';

  // Messages
  static const String expenseAdded = 'Expense added successfully';
  static const String expenseUpdated = 'Expense updated successfully';
  static const String expenseDeleted = 'Expense deleted';
  static const String deleteConfirmTitle = 'Delete Expense?';
  static const String deleteConfirmMessage = 'This action cannot be undone.';
  static const String noExpensesFound = 'No expenses found';
  static const String noExpensesSubtitle = 'Tap the + button to add your first expense';

  // Settings
  static const String darkMode = 'Dark Mode';
  static const String about = 'About';
  static const String version = 'Version';
}
