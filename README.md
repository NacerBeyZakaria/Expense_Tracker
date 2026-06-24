# Expense Tracker

A personal finance tracker built with Flutter, Provider, SQLite, and fl_chart.

## Getting started

1. Copy this `expense_tracker/` folder into a normal Flutter project, or run
   `flutter create .` inside this folder first if you want Flutter to
   regenerate the platform folders (`android/`, `windows/`, `web/`, etc.) —
   they are not included here since this was generated as a pure `lib/`
   source tree.
2. Run `flutter pub get`.
3. Run `flutter run` (pick your target device/platform).

## Platform notes

`sqflite` only ships native support for Android, iOS, and macOS. Since this
spec also targets Windows and Web, `main.dart` swaps in the correct database
factory at startup:

- Android / iOS / macOS → default `sqflite` factory (no setup needed)
- Windows / Linux → `sqflite_common_ffi`
- Web → `sqflite_common_ffi_web`

If you only need Android, you can remove the `sqflite_common_ffi*`
dependencies and the `_initDatabaseFactory()` call in `main.dart` to simplify
things.

## Project structure

```
lib/
  main.dart
  core/
    constants/   - colors, strings, categories
    theme/       - light + dark Material 3 themes
    utils/       - currency/date formatting helpers
  models/        - Expense model
  services/      - SQLite database service (CRUD)
  providers/     - ExpenseProvider, ThemeProvider (state management)
  screens/
    dashboard/
    expenses/    - list, add, edit
    statistics/  - charts
    settings/
  widgets/       - CustomButton, ExpenseCard, CategoryChip, ExpenseForm, charts
```

## Adding fonts/icons

`assets/images/` and `assets/icons/` are empty placeholders — drop your own
assets in and they'll be picked up automatically since the folders are
already declared in `pubspec.yaml`. Typography is handled by `google_fonts`
(Poppins), so no local font files are required.
"# Expense_Tracker" 
