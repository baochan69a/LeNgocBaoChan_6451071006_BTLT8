class Student {
  int? id;
  String name;
  Student({this.id, required this.name});
  Map<String, dynamic> toMap() => {'id': id, 'name': name};
  factory Student.fromMap(Map<String, dynamic> m) =>
      Student(id: m['id'], name: m['name']);
}

class Course {
  int? id;
  String name;
  Course({this.id, required this.name});
  Map<String, dynamic> toMap() => {'id': id, 'name': name};
  factory Course.fromMap(Map<String, dynamic> m) =>
      Course(id: m['id'], name: m['name']);
}

class Enrollment {
  int? id;
  int studentId;
  int courseId;
  Enrollment({this.id, required this.studentId, required this.courseId});
  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'courseId': courseId,
  };
}
