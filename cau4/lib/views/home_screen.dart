import 'package:flutter/material.dart';
import '../controllers/db_helper.dart';
import '../models/category.dart';
import '../models/expense.dart';
import 'expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _expenses = [];
  List<Map<String, dynamic>> _totals = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final expenses = await DBHelper.getExpenses();
    final totals = await DBHelper.getTotalByCategory();
    setState(() {
      _expenses = expenses;
      _totals = totals;
    });
  }

  // Dialog thêm nhanh Danh mục
  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm Loại Chi Tiêu'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ví dụ: Ăn uống, Học tập...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await DBHelper.insertCategory(Category(name: controller.text));
                if (mounted) Navigator.pop(context);
                _loadData();
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MSSV: 6451071006 - Chi Tiêu'),
        backgroundColor: Colors.orangeAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: _showAddCategoryDialog,
            tooltip: 'Thêm Danh mục',
          ),
        ],
      ),
      body: Column(
        children: [
          // Thống kê tổng tiền
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.orange.shade50,
            height: 120,
            child: _totals.isEmpty
                ? const Center(child: Text('Chưa có dữ liệu thống kê'))
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _totals.length,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _totals[index]['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_totals[index]['total']} đ',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1, thickness: 1),
          // Danh sách chi tiêu
          Expanded(
            child: ListView.builder(
              itemCount: _expenses.length,
              itemBuilder: (context, index) {
                final exp = _expenses[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.orangeAccent,
                      child: Icon(Icons.attach_money, color: Colors.white),
                    ),
                    title: Text(
                      '${exp.amount} đ',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    subtitle: Text(
                      'Loại: ${exp.categoryName ?? "Không rõ"}\nGhi chú: ${exp.note}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExpenseScreen(expense: exp),
                              ),
                            );
                            _loadData(); // Cập nhật lại list sau khi sửa
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await DBHelper.deleteExpense(exp.id!);
                            _loadData();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.add),
        onPressed: () async {
          final cats = await DBHelper.getCategories();
          if (cats.isEmpty) {
            if (mounted)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Vui lòng thêm loại chi tiêu (ở góc trên phải) trước!',
                  ),
                ),
              );
            return;
          }
          if (mounted)
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseScreen()),
            );
          _loadData();
        },
      ),
    );
  }
}
