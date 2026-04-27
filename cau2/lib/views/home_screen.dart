import 'package:flutter/material.dart';
import '../controllers/db_helper.dart';
import '../models/category.dart';
import '../models/note.dart';
import 'note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  List<Category> _categories = [];
  int _selectedFilterId = 0; // 0 là Tất cả

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final categories = await DBHelper.getCategories();
    final notes = await DBHelper.getNotes(filterCategoryId: _selectedFilterId);
    setState(() {
      _categories = categories;
      _notes = notes;
    });
  }

  // Hàm hiển thị hộp thoại thêm danh mục
  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm Danh Mục'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nhập tên danh mục...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await DBHelper.insertCategory(Category(name: controller.text));
                Navigator.pop(context);
                _loadData();
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MSSV: 6451071006'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder),
            tooltip: 'Tạo danh mục mới',
            onPressed: _showAddCategoryDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Phần Dropdown lọc danh mục
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Text(
                  'Lọc theo: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<int>(
                    value: _selectedFilterId,
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 0,
                        child: Text('Tất cả danh mục'),
                      ),
                      ..._categories.map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedFilterId = val!);
                      _loadData();
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          // Phần hiển thị danh sách Note
          Expanded(
            child: ListView.builder(
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return ListTile(
                  title: Text(
                    note.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  // Hiển thị tên danh mục ở subtitle
                  subtitle: Text(
                    'DM: ${note.categoryName ?? "Không rõ"}\n${note.content}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await DBHelper.deleteNote(note.id!);
                      _loadData();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          if (_categories.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Vui lòng tạo Danh mục trước!')),
            );
            return;
          }
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NoteScreen()),
          );
          _loadData();
        },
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
