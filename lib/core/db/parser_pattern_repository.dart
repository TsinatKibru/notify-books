import 'package:sqflite/sqflite.dart';
import '../models/parser_pattern_model.dart';
import 'database_helper.dart';

class ParserPatternRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Get all active patterns
  Future<List<ParserPatternModel>> getActivePatterns() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'parser_patterns',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'is_builtin DESC, id ASC', // Built-in patterns first
    );
    
    return maps.map((map) => ParserPatternModel.fromMap(map)).toList();
  }

  // Get all patterns (for settings UI)
  Future<List<ParserPatternModel>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'parser_patterns',
      orderBy: 'is_builtin DESC, id ASC',
    );
    
    return maps.map((map) => ParserPatternModel.fromMap(map)).toList();
  }

  // Insert new custom pattern
  Future<int> insert(ParserPatternModel pattern) async {
    final db = await _dbHelper.database;
    return await db.insert('parser_patterns', pattern.toMap());
  }

  // Update pattern
  Future<int> update(ParserPatternModel pattern) async {
    final db = await _dbHelper.database;
    return await db.update(
      'parser_patterns',
      pattern.toMap(),
      where: 'id = ?',
      whereArgs: [pattern.id],
    );
  }

  // Toggle pattern active status
  Future<int> toggleActive(int id, bool isActive) async {
    final db = await _dbHelper.database;
    return await db.update(
      'parser_patterns',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete custom pattern (cannot delete built-in)
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'parser_patterns',
      where: 'id = ? AND is_builtin = ?',
      whereArgs: [id, 0],
    );
  }
}
