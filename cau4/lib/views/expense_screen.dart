import 'package:flutter/material.dart';
import '../controllers/db_helper.dart';
import '../models/category.dart';
import '../models/expense.dart';

class ExpenseScreen extends StatefulWidget {
  final Expense? expense;
  const ExpenseScreen({super.key, this.expense});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  List<Category> _categories = [];
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    // Nếu có truyền expense vào tức là đang Sửa
    if (widget.expense != null) {
      _amountController.text = widget.expense!.amount.toString();
      _noteController.text = widget.expense!.note;
      _selectedCategoryId = widget.expense!.categoryId;
    }
  }

  Future<void> _loadCategories() async {
    final categories = await DBHelper.getCategories();
    setState(() {
      _categories = categories;
      // Chọn sẵn danh mục đầu tiên nếu đang Thêm mới
      if (widget.expense == null && _categories.isNotEmpty) {
        _selectedCategoryId = _categories.first.id;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Thêm Chi Tiêu' : 'Sửa Chi Tiêu'),
        backgroundColor: Colors.orangeAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'Loại chi tiêu'),
              value: _selectedCategoryId,
              items: _categories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Số tiền (VNĐ)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Ghi chú'),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
              ),
              onPressed: () async {
                if (_selectedCategoryId == null ||
                    _amountController.text.isEmpty)
                  return;

                final amount = double.tryParse(_amountController.text) ?? 0;
                final expense = Expense(
                  id: widget.expense?.id,
                  amount: amount,
                  note: _noteController.text,
                  categoryId: _selectedCategoryId!,
                );

                if (widget.expense == null) {
                  await DBHelper.insertExpense(expense);
                } else {
                  await DBHelper.updateExpense(expense);
                }

                if (mounted) Navigator.pop(context);
              },
              child: const Text(
                'Lưu',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
