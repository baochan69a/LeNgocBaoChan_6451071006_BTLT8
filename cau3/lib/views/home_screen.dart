import 'package:flutter/material.dart';
import '../controllers/db_helper.dart';
import '../controllers/file_helper.dart';
import '../models/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await DBHelper.getTasks();
    setState(() => _tasks = tasks);
  }

  // Mở hộp thoại thêm Task
  Future<void> _showAddTaskDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm công việc'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nhập tên công việc...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await DBHelper.insertTask(Task(title: controller.text));
                if (mounted) Navigator.pop(context);
                _loadTasks();
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    await FileHelper.exportTasks(_tasks);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã Export thành công vào JSON!')),
      );
    }
  }

  Future<void> _importData() async {
    final importedTasks = await FileHelper.importTasks();
    if (importedTasks.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không tìm thấy file backup!')),
        );
      }
      return;
    }

    // Xóa data cũ và thêm data từ file JSON vào DB
    await DBHelper.clearAll();
    for (var task in importedTasks) {
      // Đặt id = null để SQLite tự tăng lại ID tránh lỗi trùng lặp
      await DBHelper.insertTask(Task(title: task.title, isDone: task.isDone));
    }

    _loadTasks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã Import dữ liệu từ JSON!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MSSV: 6451071006 - To Do'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // Nút Import / Export
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _exportData,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Export JSON'),
                ),
                ElevatedButton.icon(
                  onPressed: _importData,
                  icon: const Icon(Icons.download),
                  label: const Text('Import JSON'),
                ),
              ],
            ),
          ),
          const Divider(),
          // Danh sách công việc
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return CheckboxListTile(
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isDone ? Colors.grey : Colors.black,
                    ),
                  ),
                  value: task.isDone,
                  onChanged: (bool? value) async {
                    if (value != null) {
                      task.isDone = value;
                      await DBHelper.updateTask(task);
                      _loadTasks();
                    }
                  },
                  secondary: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await DBHelper.deleteTask(task.id!);
                      _loadTasks();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const BottomAppBar(
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            '6451071006',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
