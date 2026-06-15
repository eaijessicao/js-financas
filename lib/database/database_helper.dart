import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaction.dart';

class DatabaseHelper {
  DatabaseHelper._init();

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB('financas.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // ---------------------------------------------------------------------
  // CRUD básico
  // ---------------------------------------------------------------------

  Future<int> insertTransaction(TransactionRecord transaction) async {
    final db = await database;
    return db.insert('transactions', transaction.toMap());
  }

  Future<List<TransactionRecord>> getAllTransactions() async {
    final db = await database;
    final result = await db.query('transactions', orderBy: 'date DESC, id DESC');
    return result.map((map) => TransactionRecord.fromMap(map)).toList();
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------
  // Consultas usadas no dashboard / gráficos
  // ---------------------------------------------------------------------

  /// Saldo total (todas as receitas - todas as despesas)
  Future<double> getTotalBalance() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(CASE WHEN type = 'receita' THEN amount ELSE -amount END) as total
      FROM transactions
    ''');
    final total = result.first['total'];
    if (total == null) return 0.0;
    return (total as num).toDouble();
  }

  /// Receitas e despesas do mês atual
  Future<Map<String, double>> getCurrentMonthSummary() async {
    final db = await database;
    final now = DateTime.now();
    final monthStr = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final result = await db.rawQuery('''
      SELECT type, SUM(amount) as total
      FROM transactions
      WHERE substr(date, 1, 7) = ?
      GROUP BY type
    ''', [monthStr]);

    double income = 0;
    double expense = 0;
    for (final row in result) {
      final type = row['type'] as String;
      final value = (row['total'] as num).toDouble();
      if (type == 'receita') {
        income = value;
      } else {
        expense = value;
      }
    }
    return {'income': income, 'expense': expense};
  }

  /// Saldo (receitas - despesas) de cada mês, ordenado cronologicamente.
  /// Chave no formato "yyyy-MM" (ex: "2026-06").
  Future<Map<String, double>> getMonthlyBalances() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT
        substr(date, 1, 7) as month,
        SUM(CASE WHEN type = 'receita' THEN amount ELSE -amount END) as balance
      FROM transactions
      GROUP BY month
      ORDER BY month ASC
    ''');

    final map = <String, double>{};
    for (final row in result) {
      map[row['month'] as String] = (row['balance'] as num).toDouble();
    }
    return map;
  }

  /// Total de despesas por categoria (para o gráfico de pizza)
  Future<Map<String, double>> getExpensesByCategory() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT category, SUM(amount) as total
      FROM transactions
      WHERE type = 'despesa'
      GROUP BY category
      ORDER BY total DESC
    ''');

    final map = <String, double>{};
    for (final row in result) {
      map[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return map;
  }
}
