import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/task.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  Database? _database;

  Future<void> initDatabase() async {
    if (_database != null) return;

    final String databasePath;

    if (kIsWeb) {
      databasePath = 'mytask.db';
    } else {
      final directory = await getDatabasesPath();
      databasePath = join(directory, 'mytask.db');
    }

    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            course TEXT NOT NULL,
            description TEXT NOT NULL,
            deadline TEXT NOT NULL,
            isDone INTEGER NOT NULL DEFAULT 0,
            photoBase64 TEXT,
            latitude REAL,
            longitude REAL
          )
        ''');
      },
    );
  }

  Future<Database> get database async {
    if (_database == null) {
      await initDatabase();
    }

    return _database!;
  }

  Future<int> insertTask(Task task) async {
    final db = await database;

    final data = task.toMap();
    data.remove('id');

    return db.insert('tasks', data);
  }

  Future<List<Task>> getTasks() async {
    final db = await database;

    final result = await db.query(
      'tasks',
      orderBy: 'deadline ASC',
    );

    return result.map((item) => Task.fromMap(item)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;

    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;

    return db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
