import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../controllers/db_helper.dart';
import '../models/image_model.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<ImageModel> _images = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  // Tải danh sách ảnh từ SQLite
  Future<void> _loadImages() async {
    final images = await DBHelper.getImages();
    setState(() {
      _images = images;
    });
  }

  // Chức năng chọn ảnh từ thư viện, lưu thành file offline và ghi vào DB
  Future<void> _pickAndSaveImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return;

    // Lấy thư mục documents nội bộ của app để lưu file offline
    final directory = await getApplicationDocumentsDirectory();
    final String fileName = p.basename(pickedFile.path);
    final String savedPath = p.join(directory.path, fileName);

    // 1. Lưu ảnh dưới dạng file (copy file từ thư viện vào thư mục app)
    final File savedFile = await File(pickedFile.path).copy(savedPath);

    // 2. Lưu đường dẫn file vào database
    final newImage = ImageModel(path: savedFile.path);
    await DBHelper.insertImage(newImage);

    // Cập nhật lại GridView
    _loadImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MSSV: 6451071006 - Câu 6'),
        backgroundColor: Colors.indigo,
      ),
      body: _images.isEmpty
          ? const Center(
              child: Text('Chưa có ảnh nào, hãy nhấn nút + để thêm.'),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // Gallery dạng lưới 3 cột
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _images.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_images[index].path),
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickAndSaveImage,
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add_photo_alternate, color: Colors.white),
      ),
    );
  }
}
