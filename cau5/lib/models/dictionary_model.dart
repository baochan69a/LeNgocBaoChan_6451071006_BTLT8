class DictionaryItem {
  final int? id;
  final String word;
  final String meaning;

  DictionaryItem({this.id, required this.word, required this.meaning});

  // Chuyển từ Map của SQLite sang Object
  factory DictionaryItem.fromMap(Map<String, dynamic> map) {
    return DictionaryItem(
      id: map['id'],
      word: map['word'],
      meaning: map['meaning'],
    );
  }

  // Chuyển từ Object sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {'id': id, 'word': word, 'meaning': meaning};
  }
}
