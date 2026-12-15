import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'demo_seeder.dart';

/// Gère l'ouverture, la création du schéma et le peuplement initial SQLite.
class DbHelper {
  static const String databaseName = 'buswatch_campus.db';
  static const int databaseVersion = 1;

  final DatabaseFactory? _customFactory;
  final String? _customPath;
  Database? _database;

  DbHelper({
    DatabaseFactory? databaseFactory,
    String? databasePath,
  })  : _customFactory = databaseFactory,
        _customPath = databasePath;

  static final DbHelper instance = DbHelper();

  /// Retourne l'instance ouverte de la base SQLite (singleton par DbHelper).
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final factory = _customFactory;
    final String dbPath;
    if (_customPath != null) {
      dbPath = _customPath;
    } else {
      final basePath = await getDatabasesPath();
      dbPath = p.join(basePath, databaseName);
    }

    final options = OpenDatabaseOptions(
      version: databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await DemoSeeder.seed(db);
      },
      onOpen: (db) async {
        await DemoSeeder.seedIfEmpty(db);
      },
    );

    if (factory != null) {
      return factory.openDatabase(dbPath, options: options);
    }
    return openDatabase(dbPath,
        version: options.version,
        onConfigure: options.onConfigure,
        onCreate: options.onCreate,
        onOpen: options.onOpen);
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE bus_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bus_stops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        stop_order INTEGER NOT NULL,
        mins_from_prev INTEGER NOT NULL,
        FOREIGN KEY (line_id) REFERENCES bus_lines(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        stop_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        crowd_level INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (line_id) REFERENCES bus_lines(id) ON DELETE CASCADE,
        FOREIGN KEY (stop_id) REFERENCES bus_stops(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_bus_stops_line_order ON bus_stops (line_id, stop_order)',
    );
    await db.execute(
      'CREATE INDEX idx_reports_line_created ON reports (line_id, created_at DESC)',
    );
  }

  /// Ferme la base de données (utile notamment dans les tests unitaires).
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
