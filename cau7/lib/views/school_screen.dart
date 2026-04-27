import 'package:flutter/material.dart';
import '../controllers/db_helper.dart';
import '../models/app_models.dart';

class SchoolScreen extends StatefulWidget {
  const SchoolScreen({super.key});

  @override
  State<SchoolScreen> createState() => _SchoolScreenState();
}

class _SchoolScreenState extends State<SchoolScreen> {
  List<Student> _students = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DBHelper.getStudents();
    setState(() => _students = data);
  }

  // Dialog nhập tên để Thêm Sinh viên / Môn học
  Future<void> _showAddDialog(String title, Function(String) onAdd) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Nhập tên..."),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                onAdd(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text("Thêm"),
          ),
        ],
      ),
    );
    _loadData();
  }

  // Dialog Đăng ký môn học cho sinh viên (Sử dụng CheckboxListTile)
  Future<void> _showEnrollmentDialog(Student student) async {
    final courses = await DBHelper.getCourses();
    final enrolledIds = await DBHelper.getEnrolledCourseIds(student.id!);

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Đăng ký môn: ${student.name}"),
            content: SizedBox(
              width: double.maxFinite,
              child: StatefulBuilder(
                builder: (context, setDialogState) {
                  if (courses.isEmpty)
                    return const Text("Chưa có môn học nào trong hệ thống.");
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: courses.length,
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      final isChecked = enrolledIds.contains(course.id);
                      return CheckboxListTile(
                        title: Text(course.name),
                        value: isChecked,
                        onChanged: (bool? value) async {
                          if (value != null) {
                            await DBHelper.toggleEnrollment(
                              student.id!,
                              course.id!,
                              value,
                            );
                            if (value) {
                              enrolledIds.add(course.id!);
                            } else {
                              enrolledIds.remove(course.id);
                            }
                            setDialogState(
                              () {},
                            ); // Cập nhật lại Checkbox trong Dialog
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadData(); // Cập nhật lại UI chính sau khi đóng hộp thoại
                },
                child: const Text("Đóng"),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Đã thêm MSSV của bạn vào đây nè!
        title: const Text('MSSV: 6451071006 - Câu 7'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.book),
            tooltip: 'Thêm Môn Học',
            onPressed: () => _showAddDialog(
              "Thêm Môn Học Mới",
              (name) => DBHelper.insertCourse(Course(name: name)),
            ),
          ),
        ],
      ),
      body: _students.isEmpty
          ? const Center(child: Text("Chưa có sinh viên nào. Nhấn + để thêm."))
          : ListView.builder(
              itemCount: _students.length,
              itemBuilder: (context, index) {
                final student = _students[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.teal,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      student.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    // FutureBuilder để lấy danh sách môn học của sinh viên này
                    subtitle: FutureBuilder<String>(
                      future: DBHelper.getStudentCourseNames(student.id!),
                      builder: (context, snapshot) {
                        return Text(
                          snapshot.data ?? "Đang tải...",
                          style: const TextStyle(color: Colors.grey),
                        );
                      },
                    ),
                    trailing: const Icon(Icons.edit_note, color: Colors.teal),
                    onTap: () => _showEnrollmentDialog(student),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(
          "Thêm Sinh Viên Mới",
          (name) => DBHelper.insertStudent(Student(name: name)),
        ),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}
