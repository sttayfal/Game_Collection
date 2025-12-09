import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/game.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('game_collection.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE games ADD COLUMN description TEXT");
          await db.execute("ALTER TABLE games ADD COLUMN image_url TEXT");
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE games(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      platform TEXT NOT NULL,
      status TEXT NOT NULL,
      rating REAL NOT NULL,
      acquired_at INTEGER,
      description TEXT,
      image_url TEXT
    );
  ''');

    // Индексы для быстрого поиска и сортировки
    await db.execute('CREATE INDEX idx_games_title ON games(title);');
    await db.execute('CREATE INDEX idx_games_platform ON games(platform);');
    await db.execute('CREATE INDEX idx_games_status ON games(status);');
    await db.execute('CREATE INDEX idx_games_rating ON games(rating);');
  }



  Future<int> insertGame(Game game) async {
    final db = await database;
    return await db.insert('games', game.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Game>> getGames({
    String? query,         // поиск по названию
    String? platform,      // фильтр по платформе
    String? status,        // фильтр по статусу
    String sortBy = 'title',
    bool desc = false,
  }) async {
    final db = await database;

    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('title LIKE ?');
      whereArgs.add('%${query.trim()}%');
    }
    if (platform != null && platform.isNotEmpty) {
      whereClauses.add('platform = ?');
      whereArgs.add(platform);
    }
    if (status != null && status.isNotEmpty) {
      whereClauses.add('status = ?');
      whereArgs.add(status);
    }

    final where = whereClauses.isEmpty ? null : whereClauses.join(' AND ');
    final order = '$sortBy ${desc ? 'DESC' : 'ASC'}';

    final result = await db.query(
      'games',
      where: where,
      whereArgs: whereArgs,
      orderBy: order,
    );
    return result.map((e) => Game.fromMap(e)).toList();
  }

  Future<Game?> getGameById(int id) async {
    final db = await database;
    final result =
    await db.query('games', where: 'id = ?', whereArgs: [id], limit: 1);
    if (result.isEmpty) return null;
    return Game.fromMap(result.first);
  }

  Future<int> updateGame(Game game) async {
    final db = await database;
    return await db.update(
      'games',
      game.toMap(),
      where: 'id = ?',
      whereArgs: [game.id],
    );
  }

  Future<int> deleteGame(int id) async {
    final db = await database;
    return await db.delete('games', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    final db = await database;
    await db.delete('games');
  }
}
