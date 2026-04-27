class Expense {
  int? id;
  double amount;
  String note;
  int categoryId;
  String? categoryName; // Dùng để hiển thị tên danh mục khi JOIN bảng

  Expense({
    this.id,
    required this.amount,
    required this.note,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'amount': amount,
    'note': note,
    'categoryId': categoryId,
  };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'],
    amount: (map['amount'] as num).toDouble(),
    note: map['note'],
    categoryId: map['categoryId'],
    categoryName: map['categoryName'],
  );
}
