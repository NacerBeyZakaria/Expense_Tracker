// ignore_for_file: avoid_web_libraries_in_flutter
//
// This file is only compiled when dart.library.html is available, i.e. on
// Flutter Web. The ignore above silences the lint that normally discourages
// dart:html imports — it's intentional and correct here.

import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter/foundation.dart' show debugPrint;

import '../../models/expense.dart';

/// Web (Chrome / any browser) database backend.
///
/// Uses window.localStorage to persist expenses as a JSON array, so data
/// survives page reloads without any server, worker script, or WebAssembly
/// binary. All operations are O(n) in the number of stored expenses, which
/// is fine for a personal finance app.
///
/// Storage keys:
///   'et_expenses'  → JSON-encoded List<Map> of all expense rows
///   'et_next_id'   → int, the next auto-increment primary key value
class DatabaseService {
  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  static const _expensesKey = 'et_expenses';
  static const _nextIdKey = 'et_next_id';

  // ---- Private helpers -----------------------------------------------------

  List<Map<String, dynamic>> _readAll() {
    final raw = html.window.localStorage[_expensesKey];
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = json.decode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('[DB-Web] Failed to decode stored expenses, resetting: $e');
      html.window.localStorage.remove(_expensesKey);
      return [];
    }
  }

  void _writeAll(List<Map<String, dynamic>> rows) {
    html.window.localStorage[_expensesKey] = json.encode(rows);
  }

  int _nextId() {
    final raw = html.window.localStorage[_nextIdKey];
    return raw != null ? int.parse(raw) : 1;
  }

  void _bumpId(int usedId) {
    html.window.localStorage[_nextIdKey] = '${usedId + 1}';
  }

  // ---- Public API (mirrors database_service_native.dart exactly) -----------

  Future<int> insertExpense(Expense expense) async {
    final rows = _readAll();
    final id = _nextId();
    final map = expense.toMap();
    map['id'] = id;
    rows.add(map);
    _writeAll(rows);
    _bumpId(id);
    debugPrint('[DB-Web] insertExpense → id=$id  total=${rows.length}');
    return id;
  }

  Future<int> updateExpense(Expense expense) async {
    final rows = _readAll();
    final index = rows.indexWhere((r) => r['id'] == expense.id);
    if (index == -1) {
      debugPrint('[DB-Web] updateExpense: id=${expense.id} not found');
      return 0;
    }
    rows[index] = expense.toMap();
    _writeAll(rows);
    debugPrint('[DB-Web] updateExpense id=${expense.id} → 1 row updated');
    return 1;
  }

  Future<int> deleteExpense(int id) async {
    final rows = _readAll();
    final before = rows.length;
    rows.removeWhere((r) => r['id'] == id);
    _writeAll(rows);
    final deleted = before - rows.length;
    debugPrint('[DB-Web] deleteExpense id=$id → $deleted row(s) removed');
    return deleted;
  }

  Future<List<Expense>> getAllExpenses() async {
    final rows = _readAll();
    // Sort descending by date string (ISO 8601 sorts lexicographically).
    rows.sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    debugPrint('[DB-Web] getAllExpenses → ${rows.length} record(s)');
    return rows.map(Expense.fromMap).toList();
  }

  Future<List<Expense>> getExpensesByCategory(String category) async {
    final rows = _readAll()
        .where((r) => r['category'] == category)
        .toList()
      ..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    return rows.map(Expense.fromMap).toList();
  }
}
