import 'package:flutter/material.dart';
import '../models/dictionary_model.dart';
import '../controllers/dictionary_controller.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final DictionaryController _controller = DictionaryController();
  List<DictionaryItem> _results = [];

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    await _controller.initData();
    _onSearch(""); // Load toàn bộ lúc đầu
  }

  void _onSearch(String val) async {
    final data = await _controller.search(val);
    setState(() {
      _results = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Câu 5 - Từ điển SQLite')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: _onSearch,
              decoration: const InputDecoration(
                labelText: 'Tìm kiếm từ vựng',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(
                    _results[index].word,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(_results[index].meaning),
                  leading: const Icon(Icons.book),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
