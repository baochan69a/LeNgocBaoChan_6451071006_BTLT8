import 'package:flutter/material.dart';
import 'views/gallery_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Bài 6 - Lưu Ảnh Offline',
      home: GalleryScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
