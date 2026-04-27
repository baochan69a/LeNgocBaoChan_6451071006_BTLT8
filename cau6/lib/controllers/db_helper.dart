import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/image_model.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDatabase() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'gallery_db.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE images(id INTEGER PRIMARY KEY AUTOINCREMENT, path TEXT)',
        );
      },
    );
    return _db!;
  }

  // Lưu đường dẫn file vào database
  static Future<int> insertImage(ImageModel image) async {
    final db = await getDatabase();
    return await db.insert('images', image.toMap());
  }

  // Lấy toàn bộ ảnh từ database
  static Future<List<ImageModel>> getImages() async {
    final db = await getDatabase();
    final List<Map<String, dynamic>> maps = await db.query(
      'images',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => ImageModel.fromMap(maps[i]));
  }
}
