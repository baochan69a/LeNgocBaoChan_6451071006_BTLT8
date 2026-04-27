import 'package:flutter/material.dart';
import 'views/home_sceen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'App Ghi Chú',
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
