import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/task.dart';

class FileHelper {
  // Lấy đường dẫn an toàn trên thiết bị (Android/iOS)
  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  static Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/tasks_backup.json');
  }

  // Nút Export: Ghi list Task ra file JSON
  static Future<void> exportTasks(List<Task> tasks) async {
    final file = await _localFile;
    List<Map<String, dynamic>> jsonList = tasks.map((t) => t.toMap()).toList();
    String jsonString = jsonEncode(jsonList);
    await file.writeAsString(jsonString);
  }

  // Nút Import: Đọc file JSON lên thành list Task
  static Future<List<Task>> importTasks() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) return [];

      String contents = await file.readAsString();
      List<dynamic> jsonList = jsonDecode(contents);
      return jsonList.map((item) => Task.fromMap(item)).toList();
    } catch (e) {
      return [];
    }
  }
}
