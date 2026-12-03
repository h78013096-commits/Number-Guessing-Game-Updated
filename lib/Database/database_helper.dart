
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('guess_history.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE guesses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number INTEGER NOT NULL,
        result TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertGuess(int number, String result) async {
    final db = await instance.database;

    return await db.insert('guesses', {
      'number': number,
      'result': result,
    });
  }

  Future<List<Map<String, dynamic>>> getGuesses() async {
    final db = await instance.database;

    return await db.query(
      'guesses',
      orderBy: 'id DESC',
    );
  }

  Future<int> deleteGuess(int id) async {
    final db = await instance.database;

    return await db.delete(
      'guesses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
