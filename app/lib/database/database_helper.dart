import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/project.dart';

/// Local sqflite storage for saved fence projects.
///
/// Everything stays on the phone. No cloud, no account, no sync.
/// One table, one database file: `fence_calculator.db`.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'fence_calculator.db';
  static const int _dbVersion = 1;
  static const String tableProjects = 'projects';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final String databasesPath = await getDatabasesPath();
    final String path = join(databasesPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $tableProjects (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            fenceType TEXT NOT NULL,
            length REAL NOT NULL,
            height REAL NOT NULL,
            spacing REAL NOT NULL,
            panelWidth REAL NOT NULL,
            picketWidth REAL NOT NULL,
            picketGap REAL NOT NULL,
            gates INTEGER NOT NULL,
            gateWidth REAL NOT NULL,
            wastePercent REAL NOT NULL,
            postPrice REAL NOT NULL,
            panelPrice REAL NOT NULL,
            picketPrice REAL NOT NULL,
            railPrice REAL NOT NULL,
            wirePricePerUnit REAL NOT NULL,
            concreteBagPrice REAL NOT NULL,
            gatePrice REAL NOT NULL,
            isMetric INTEGER NOT NULL,
            createdAt INTEGER NOT NULL,
            updatedAt INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  /// Inserts a new project and returns it with its new id.
  Future<FenceProject> insert(FenceProject project) async {
    final Database db = await database;
    final Map<String, dynamic> map = project.toMap()..remove('id');
    final int id = await db.insert(tableProjects, map);
    return project.copyWith(id: id);
  }

  /// Updates an existing project (must have an id). Returns rows changed.
  Future<int> update(FenceProject project) async {
    final Database db = await database;
    final Map<String, dynamic> map = project.toMap()..remove('id');
    return db.update(
      tableProjects,
      map,
      where: 'id = ?',
      whereArgs: <Object?>[project.id],
    );
  }

  /// Saves a project: insert when new, update when it already has an id.
  Future<FenceProject> save(FenceProject project) async {
    if (project.id == null) return insert(project);
    await update(project);
    return project;
  }

  /// All saved projects, most recently updated first.
  Future<List<FenceProject>> getAll() async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      tableProjects,
      orderBy: 'updatedAt DESC',
    );
    return rows.map(FenceProject.fromMap).toList();
  }

  /// One project by id, or null when it was deleted.
  Future<FenceProject?> getById(int id) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      tableProjects,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return FenceProject.fromMap(rows.first);
  }

  /// Duplicates a project under a new name ("<name> (copy)").
  Future<FenceProject> duplicate(FenceProject project) async {
    final FenceProject copy = project.copyWith(
      id: null,
      name: '${project.name} (copy)',
    );
    return insert(copy);
  }

  /// Deletes a project. Returns rows deleted (0 or 1).
  Future<int> delete(int id) async {
    final Database db = await database;
    return db.delete(
      tableProjects,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Test helper: closes the database so a fresh one can be opened.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
