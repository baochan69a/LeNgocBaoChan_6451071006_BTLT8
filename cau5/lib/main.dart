import 'package:flutter/material.dart';
import 'views/dictionary_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      home: DictionaryScreen(),
      debugShowCheckedModeBanner: false,
    ),
  );
}
