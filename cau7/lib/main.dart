import 'package:flutter/material.dart';
import 'views/school_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: SchoolScreen()),
  );
}
