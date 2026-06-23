import 'package:sqflite/sqflite.dart';
import '../models/transaction_model.dart';
import 'database_helper.dart';

class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Create
  Future<int> insert(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    
    // Duplicate detection: check for similar transaction within 60 seconds
    if (!transaction.isManual) {
      final duplicates = await db.query(
        'transactions',
        where: 'ABS(amount - ?) <= 1 AND type = ? AND ABS(timestamp - ?) <= 60000',
        whereArgs: [transaction.amount, transaction.type, transaction.timestamp],
      );
      
      if (duplicates.isNotEmpty) {
        // Skip duplicate
        return -1;
      }
    }
    
    return await db.insert('transactions', transaction.toMap());
  }

  // Read all transactions
  Future<List<TransactionModel>> getAll({
    String? sourceFilter,
    String? typeFilter,
    int? startTimestamp,
    int? endTimestamp,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    final db = await _dbHelper.database;
    
    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];
    
    if (sourceFilter != null && sourceFilter != 'all') {
      whereClauses.add('source = ?');
      whereArgs.add(sourceFilter);
    }
    
    if (typeFilter != null && typeFilter != 'all') {
      whereClauses.add('type = ?');
      whereArgs.add(typeFilter);
    }
    
    if (startTimestamp != null) {
      whereClauses.add('timestamp >= ?');
      whereArgs.add(startTimestamp);
    }
    
    if (endTimestamp != null) {
      whereClauses.add('timestamp <= ?');
      whereArgs.add(endTimestamp);
    }
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      whereClauses.add('(description LIKE ? OR source LIKE ?)');
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
    }
    
    final whereClause = whereClauses.isEmpty ? null : whereClauses.join(' AND ');
    
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );
    
    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  // Get transaction by ID
  Future<TransactionModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isEmpty) return null;
    return TransactionModel.fromMap(maps.first);
  }

  // Get transactions for a specific month
  Future<List<TransactionModel>> getByMonth(DateTime month) async {
    final start = DateTime(month.year, month.month, 1).millisecondsSinceEpoch;
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59).millisecondsSinceEpoch;
    
    return getAll(startTimestamp: start, endTimestamp: end);
  }

  // Get summary statistics
  Future<Map<String, double>> getSummary({
    int? startTimestamp,
    int? endTimestamp,
  }) async {
    final db = await _dbHelper.database;
    
    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];
    
    if (startTimestamp != null) {
      whereClauses.add('timestamp >= ?');
      whereArgs.add(startTimestamp);
    }
    
    if (endTimestamp != null) {
      whereClauses.add('timestamp <= ?');
      whereArgs.add(endTimestamp);
    }
    
    final whereClause = whereClauses.isEmpty ? null : whereClauses.join(' AND ');
    
    final creditResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = ? ${whereClause != null ? "AND $whereClause" : ""}',
      ['credit', ...whereArgs],
    );
    
    final debitResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE type = ? ${whereClause != null ? "AND $whereClause" : ""}',
      ['debit', ...whereArgs],
    );
    
    final totalCredit = (creditResult.first['total'] as num).toDouble();
    final totalDebit = (debitResult.first['total'] as num).toDouble();
    
    return {
      'totalCredit': totalCredit,
      'totalDebit': totalDebit,
      'netBalance': totalCredit - totalDebit,
    };
  }

  // Get source breakdown
  Future<Map<String, Map<String, double>>> getSourceBreakdown({
    int? startTimestamp,
    int? endTimestamp,
  }) async {
    final db = await _dbHelper.database;
    
    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];
    
    if (startTimestamp != null) {
      whereClauses.add('timestamp >= ?');
      whereArgs.add(startTimestamp);
    }
    
    if (endTimestamp != null) {
      whereClauses.add('timestamp <= ?');
      whereArgs.add(endTimestamp);
    }
    
    final whereClause = whereClauses.isEmpty ? '' : 'WHERE ${whereClauses.join(' AND ')}';
    
    final results = await db.rawQuery('''
      SELECT source, type, COALESCE(SUM(amount), 0) as total 
      FROM transactions 
      $whereClause
      GROUP BY source, type
    ''', whereArgs);
    
    Map<String, Map<String, double>> breakdown = {};
    
    for (final row in results) {
      final source = row['source'] as String;
      final type = row['type'] as String;
      final total = (row['total'] as num).toDouble();
      
      if (!breakdown.containsKey(source)) {
        breakdown[source] = {'credit': 0.0, 'debit': 0.0};
      }
      
      breakdown[source]![type] = total;
    }
    
    return breakdown;
  }

  // Update
  Future<int> update(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // Delete
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete all transactions
  Future<int> deleteAll() async {
    final db = await _dbHelper.database;
    return await db.delete('transactions');
  }

  // Get count
  Future<int> getCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM transactions');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
