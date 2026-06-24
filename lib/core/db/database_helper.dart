import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notifibooks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4, // Incremented for improved BOA patterns
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Create transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        description TEXT NOT NULL,
        source TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        raw_text TEXT,
        package_name TEXT,
        is_manual INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // Create parser_patterns table
    await db.execute('''
      CREATE TABLE parser_patterns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        pattern TEXT NOT NULL,
        transaction_type TEXT NOT NULL,
        source_label TEXT NOT NULL,
        is_builtin INTEGER NOT NULL,
        is_active INTEGER NOT NULL
      )
    ''');

    // Create index for faster timestamp queries
    await db.execute('''
      CREATE INDEX idx_transactions_timestamp 
      ON transactions(timestamp DESC)
    ''');

    // Create index for source filtering
    await db.execute('''
      CREATE INDEX idx_transactions_source 
      ON transactions(source)
    ''');

    // Seed built-in patterns
    await _seedBuiltinPatterns(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Handle future migrations here
    // Never DROP tables - use ALTER TABLE ADD COLUMN
    
    if (oldVersion < 2) {
      // Version 2: Update parser patterns with better regex
      await db.delete('parser_patterns');
      await _seedBuiltinPatterns(db);
    }
    
    if (oldVersion < 3) {
      // Version 3: Add BOA patterns
      await db.delete('parser_patterns');
      await _seedBuiltinPatterns(db);
    }
    
    if (oldVersion < 4) {
      // Version 4: Improve BOA patterns and reorder for priority
      await db.delete('parser_patterns');
      await _seedBuiltinPatterns(db);
    }
  }

  Future<void> _seedBuiltinPatterns(Database db) async {
    final builtinPatterns = [
      // Bank of Abyssinia patterns (check first - more specific)
      {
        'name': 'BOA Credit',
        'pattern': r'(?:your\s+Account.*?credited|account.*?has\s+been\s+credited).*?ETB\s+([\d,]+\.?\d*)',
        'transaction_type': 'credit',
        'source_label': 'boa',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'BOA Debit',
        'pattern': r'(?:your\s+account.*?(?:was\s+)?debited|account.*?(?:was\s+)?debited).*?ETB\s+([\d,]+\.?\d*)',
        'transaction_type': 'debit',
        'source_label': 'boa',
        'is_builtin': 1,
        'is_active': 1,
      },
      
      // Telebirr patterns
      {
        'name': 'Telebirr Credit',
        'pattern': r'received\s+ETB\s+([\d,]+\.?\d*)\s+from',
        'transaction_type': 'credit',
        'source_label': 'telebirr',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'Telebirr Debit - Sent',
        'pattern': r'sent\s+ETB\s+([\d,]+\.?\d*)\s+to',
        'transaction_type': 'debit',
        'source_label': 'telebirr',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'Telebirr Debit - Paid',
        'pattern': r'(?:have\s+paid|paid)\s+ETB\s+([\d,]+\.?\d*)',
        'transaction_type': 'debit',
        'source_label': 'telebirr',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'Telebirr Debit - Bundle',
        'pattern': r'bundle\s+of\s+([\d,]+\.?\d*)\s+Birr',
        'transaction_type': 'debit',
        'source_label': 'telebirr',
        'is_builtin': 1,
        'is_active': 1,
      },
      
      // CBE patterns
      {
        'name': 'CBE Credit',
        'pattern': r'(?:credited\s+with|has\s+been\s+credited\s+with)\s+ETB\s+([\d,]+\.?\d*)',
        'transaction_type': 'credit',
        'source_label': 'cbe',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'CBE Debit',
        'pattern': r'debited\s+(?:with\s+)?ETB\s+([\d,]+\.?\d*)',
        'transaction_type': 'debit',
        'source_label': 'cbe',
        'is_builtin': 1,
        'is_active': 1,
      },
      
      // Awash patterns
      {
        'name': 'Awash Credit',
        'pattern': r'credited\s+with\s+(?:Birr|ETB)\s+([\d,]+\.?\d*)',
        'transaction_type': 'credit',
        'source_label': 'awash',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'Awash Debit',
        'pattern': r'(?:debited\s+by|transferred.*?bank.*?ETB)\s+([\d,]+\.?\d*)',
        'transaction_type': 'debit',
        'source_label': 'awash',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'Awash Transfer',
        'pattern': r'You\s+have\s+transferred.*?ETB\s+([\d,]+\.?\d*)',
        'transaction_type': 'debit',
        'source_label': 'awash',
        'is_builtin': 1,
        'is_active': 1,
      },
      
      // Generic SMS patterns (check last)
      {
        'name': 'Generic SMS Credit',
        'pattern': r'(?:credited|deposited|received)[^\d]+([\d,]+\.?\d*)',
        'transaction_type': 'credit',
        'source_label': 'sms',
        'is_builtin': 1,
        'is_active': 1,
      },
      {
        'name': 'Generic SMS Debit',
        'pattern': r'(?:debited|withdrawn|paid)[^\d]+([\d,]+\.?\d*)',
        'transaction_type': 'debit',
        'source_label': 'sms',
        'is_builtin': 1,
        'is_active': 1,
      },
    ];

    for (final pattern in builtinPatterns) {
      await db.insert('parser_patterns', pattern);
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
