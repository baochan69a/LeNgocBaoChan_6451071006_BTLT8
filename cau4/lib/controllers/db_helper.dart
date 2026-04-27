import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category.dart';
import '../models/expense.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDatabase() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'expenses_db.db'),
      version: 1,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE categories(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)',
        );
        await db.execute('''
          CREATE TABLE expenses(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            amount REAL, 
            note TEXT, 
            categoryId INTEGER,
            FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _db!;
  }

  // --- BẢNG CATEGORY ---
  static Future<int> insertCategory(Category category) async {
    final db = await getDatabase();
    return await db.insert('categories', category.toMap());
  }

  static Future<List<Category>> getCategories() async {
    final db = await getDatabase();
    final maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  // --- BẢNG EXPENSE ---
  static Future<int> insertExpense(Expense expense) async {
    final db = await getDatabase();
    return await db.insert('expenses', expense.toMap());
  }

  static Future<int> updateExpense(Expense expense) async {
    final db = await getDatabase();
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  static Future<int> deleteExpense(int id) async {
    final db = await getDatabase();
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Expense>> getExpenses() async {
    final db = await getDatabase();
    // LEFT JOIN để lấy tên category gắn vào expense
    final maps = await db.rawQuery('''
      SELECT expenses.*, categories.name as categoryName 
      FROM expenses 
      LEFT JOIN categories ON expenses.categoryId = categories.id
      ORDER BY expenses.id DESC
    ''');
    return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
  }

  // --- TÍNH TỔNG TIỀN THEO DANH MỤC ---
  static Future<List<Map<String, dynamic>>> getTotalByCategory() async {
    final db = await getDatabase();
    return await db.rawQuery('''
      SELECT categories.name, IFNULL(SUM(expenses.amount), 0) as total
      FROM categories
      LEFT JOIN expenses ON categories.id = expenses.categoryId
      GROUP BY categories.id
    ''');
  }
}
