class Task {
  int? id;
  String title;
  bool isDone;

  Task({this.id, required this.title, this.isDone = false});

  // Chuyển sang Map để lưu vào SQLite (0/1) và JSON
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'isDone': isDone ? 1 : 0,
  };

  // Đọc từ Map (SQLite/JSON) ra Object
  factory Task.fromMap(Map<String, dynamic> map) =>
      Task(id: map['id'], title: map['title'], isDone: map['isDone'] == 1);
}
