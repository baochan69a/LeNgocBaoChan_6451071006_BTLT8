import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/dictionary_model.dart';

class DictionaryController {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'dict_db.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE dictionary(id INTEGER PRIMARY KEY AUTOINCREMENT, word TEXT, meaning TEXT)',
        );
      },
    );
  }

  // Nạp dữ liệu từ JSON vào SQLite nếu DB trống
  Future<void> initData() async {
    final db = await database;
    var count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM dictionary'),
    );

    if (count == 0) {
      String jsonContent = await rootBundle.loadString('assets/data.json');
      List<dynamic> jsonData = jsonDecode(jsonContent);
      for (var item in jsonData) {
        await db.insert('dictionary', {
          'word': item['word'],
          'meaning': item['meaning'],
        });
      }
    }
  }

  // Tìm kiếm từ vựng
  Future<List<DictionaryItem>> search(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'dictionary',
      where: 'word LIKE ?',
      whereArgs: ['%$query%'],
    );
    return maps.map((e) => DictionaryItem.fromMap(e)).toList();
  }
}
