import 'package:flutter/material.dart';
import '../controllers/db_helper.dart';
import '../models/note.dart';

class NoteScreen extends StatefulWidget {
  final Note? note;
  const NoteScreen({super.key, this.note});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Thêm ghi chú' : 'Sửa ghi chú'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Tiêu đề'),
            ),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Nội dung'),
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final note = Note(
                  id: widget.note?.id,
                  title: _titleController.text,
                  content: _contentController.text,
                );

                if (widget.note == null) {
                  await DBHelper.insert(note);
                } else {
                  await DBHelper.update(note);
                }

                if (mounted) Navigator.pop(context); // Quay lại màn hình trước
              },
              child: const Text('Lưu'),
            ),
            const Spacer(),
            const Text(
              'MSSV: 6451071006',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
