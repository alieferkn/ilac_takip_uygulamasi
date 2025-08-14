import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../models/ilac.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ilaclar.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS ilaclar (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      ad TEXT NOT NULL,
      kapsulSayisi INTEGER NOT NULL,
      acTokModu TEXT NOT NULL,
      time TEXT NOT NULL,
      sonKullanim TEXT
    )
  ''');
  }

  Future<int> insertIlac(Ilac ilac) async {
    final db = await database;
    return await db.insert('ilaclar', ilac.toMap());
  }

  Future<List<Ilac>> getIlaclar() async {
    final db = await database;
    final maps = await db.query('ilaclar');
    return List.generate(maps.length, (i) => Ilac.fromMap(maps[i]));
  }

  Future<int> updateIlac(Ilac ilac) async {
    final db = await database;
    return await db.update(
      'ilaclar',
      ilac.toMap(),
      where: 'id = ?',
      whereArgs: [ilac.id],
    );
  }

  Future<int> deleteIlac(int id) async {
    final db = await database;
    return await db.delete('ilaclar', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}