import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, TargetPlatform;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import '../../models/expense.dart';

/// Native (Android / iOS / macOS / Windows / Linux) SQLite implementation.
///
/// This file is ONLY compiled on native platforms (dart.library.io) via the
/// conditional export in database_service.dart — the web build never sees it,
/// so importing sqflite_common_ffi here is safe.
///
/// FFI initialisation for Windows/Linux is done once, lazily, the first time
/// the database is opened, so main.dart stays free of any sqflite imports.
class DatabaseService {
  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  static Database? _database;
  static bool _ffiInitialised = false;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    debugPrint('[DB] Opening SQLite database…');
    _database = await _initDatabase();
    debugPrint('[DB] SQLite database ready.');
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialise the FFI factory for Windows / Linux exactly once.
    if (!_ffiInitialised &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialised = true;
      debugPrint('[DB] sqflite_common_ffi initialised for Windows/Linux.');
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expense_tracker.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        title    TEXT    NOT NULL,
        amount   REAL    NOT NULL,
        category TEXT    NOT NULL,
        note     TEXT,
        date     TEXT    NOT NULL
      )
    ''');
    debugPrint('[DB] expenses table created.');
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await _db;
    final map = expense.toMap()..remove('id');
    final id = await db.insert('expenses', map);
    debugPrint('[DB] insertExpense → id=$id');
    return id;
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await _db;
    final rows = await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
    debugPrint('[DB] updateExpense id=${expense.id} → $rows row(s) affected');
    return rows;
  }

  Future<int> deleteExpense(int id) async {
    final db = await _db;
    final rows = await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
    debugPrint('[DB] deleteExpense id=$id → $rows row(s) affected');
    return rows;
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await _db;
    final result = await db.query('expenses', orderBy: 'date DESC');
    debugPrint('[DB] getAllExpenses → ${result.length} record(s)');
    return result.map(Expense.fromMap).toList();
  }

  Future<List<Expense>> getExpensesByCategory(String category) async {
    final db = await _db;
    final result = await db.query(
      'expenses',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'date DESC',
    );
    return result.map(Expense.fromMap).toList();
  }
}
