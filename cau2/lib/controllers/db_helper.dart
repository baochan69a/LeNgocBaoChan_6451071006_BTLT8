import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category.dart';
import '../models/note.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDatabase() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'notes_v2.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute(
          'PRAGMA foreign_keys = ON',
        ); // Bật tính năng khóa ngoại
      },
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE categories(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)',
        );
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            title TEXT, 
            content TEXT, 
            categoryId INTEGER,
            FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _db!;
  }

  // --- CATEGORY CRUD ---
  static Future<int> insertCategory(Category category) async {
    final db = await getDatabase();
    return await db.insert('categories', category.toMap());
  }

  static Future<List<Category>> getCategories() async {
    final db = await getDatabase();
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  // --- NOTE CRUD ---
  static Future<int> insertNote(Note note) async {
    final db = await getDatabase();
    return await db.insert('notes', note.toMap());
  }

  static Future<List<Note>> getNotes({int? filterCategoryId}) async {
    final db = await getDatabase();
    // Dùng JOIN để lấy tên category gắn vào Note
    String query = '''
      SELECT notes.*, categories.name as categoryName 
      FROM notes 
      LEFT JOIN categories ON notes.categoryId = categories.id
    ''';
    List<dynamic> args = [];

    if (filterCategoryId != null && filterCategoryId != 0) {
      query += ' WHERE notes.categoryId = ?';
      args.add(filterCategoryId);
    }

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, args);
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  static Future<int> deleteNote(int id) async {
    final db = await getDatabase();
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
