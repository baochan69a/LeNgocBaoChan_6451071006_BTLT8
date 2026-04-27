import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/app_models.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDatabase() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'school_db.db'),
      version: 1,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE students(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)',
        );
        await db.execute(
          'CREATE TABLE courses(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)',
        );
        await db.execute(
          'CREATE TABLE enrollments(id INTEGER PRIMARY KEY AUTOINCREMENT, studentId INTEGER, courseId INTEGER, FOREIGN KEY(studentId) REFERENCES students(id) ON DELETE CASCADE, FOREIGN KEY(courseId) REFERENCES courses(id) ON DELETE CASCADE)',
        );
      },
    );
    return _db!;
  }

  // --- Chức năng: Thêm sinh viên & môn học ---
  static Future<int> insertStudent(Student s) async =>
      (await getDatabase()).insert('students', s.toMap());
  static Future<int> insertCourse(Course c) async =>
      (await getDatabase()).insert('courses', c.toMap());

  static Future<List<Student>> getStudents() async {
    final maps = await (await getDatabase()).query('students');
    return maps.map((e) => Student.fromMap(e)).toList();
  }

  static Future<List<Course>> getCourses() async {
    final maps = await (await getDatabase()).query('courses');
    return maps.map((e) => Course.fromMap(e)).toList();
  }

  // --- Chức năng: Đăng ký môn học ---
  static Future<void> toggleEnrollment(
    int studentId,
    int courseId,
    bool isEnrolled,
  ) async {
    final db = await getDatabase();
    if (isEnrolled) {
      await db.insert('enrollments', {
        'studentId': studentId,
        'courseId': courseId,
      });
    } else {
      await db.delete(
        'enrollments',
        where: 'studentId = ? AND courseId = ?',
        whereArgs: [studentId, courseId],
      );
    }
  }

  // --- Chức năng: Lấy danh sách môn của sinh viên ---
  static Future<List<int>> getEnrolledCourseIds(int studentId) async {
    final maps = await (await getDatabase()).query(
      'enrollments',
      where: 'studentId = ?',
      whereArgs: [studentId],
    );
    return maps.map((e) => e['courseId'] as int).toList();
  }

  // Lấy chuỗi tên các môn học để hiển thị UI
  static Future<String> getStudentCourseNames(int studentId) async {
    final db = await getDatabase();
    final result = await db.rawQuery(
      '''
      SELECT courses.name FROM courses 
      INNER JOIN enrollments ON courses.id = enrollments.courseId 
      WHERE enrollments.studentId = ?
    ''',
      [studentId],
    );
    if (result.isEmpty) return "Chưa đăng ký môn nào";
    return result.map((e) => e['name']).join(", ");
  }
}
