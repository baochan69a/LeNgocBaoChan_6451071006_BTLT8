class Note {
  int? id;
  String title;
  String content;
  int categoryId;
  String? categoryName; // Dùng để hiển thị tên danh mục lấy từ câu lệnh JOIN

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'content': content,
    'categoryId': categoryId,
  };

  factory Note.fromMap(Map<String, dynamic> map) => Note(
    id: map['id'],
    title: map['title'],
    content: map['content'],
    categoryId: map['categoryId'],
    categoryName: map['categoryName'],
  );
}
