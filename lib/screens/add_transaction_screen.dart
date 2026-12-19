import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/finance_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.transaction});

  final Transaction? transaction;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final title = TextEditingController();
  final amount = TextEditingController();
  bool isIncome = false;
  String category = TransactionCategories.expenses.first;
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final item = widget.transaction;
    if (item == null) return;
    title.text = item.title;
    amount.text = item.amount.toString();
    isIncome = item.isIncome;
    date = item.date;
    final categories = TransactionCategories.forType(isIncome);
    category = categories.contains(item.category)
        ? item.category
        : categories.last;
  }

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (mounted && selected != null) {
      setState(() => date = selected);
    }
  }

  Future<void> save() async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', '.'));
    if (title.text.trim().isEmpty ||
        value == null ||
        !value.isFinite ||
        value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название и сумму больше нуля')),
      );
      return;
    }

    final provider = context.read<FinanceProvider>();
    final existing = widget.transaction;
    if (existing == null) {
      await provider.addTransaction(
        title: title.text.trim(),
        amount: value,
        isIncome: isIncome,
        category: category,
        date: date,
      );
    } else {
      await provider.updateTransaction(
        existing.copyWith(
          title: title.text.trim(),
          amount: value,
          isIncome: isIncome,
          category: category,
          date: date,
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = TransactionCategories.forType(isIncome);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null ? 'Новая операция' : 'Изменить операцию',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Расход')),
              ButtonSegment(value: true, label: Text('Доход')),
            ],
            selected: {isIncome},
            onSelectionChanged: (selection) {
              setState(() {
                isIncome = selection.first;
                category = TransactionCategories.forType(isIncome).first;
              });
            },
          ),
          const SizedBox(height: 24),
          TextField(
            controller: title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Название',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Сумма в тг',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey(isIncome),
            initialValue: category,
            decoration: const InputDecoration(
              labelText: 'Категория',
              border: OutlineInputBorder(),
            ),
            items: categories
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => category = value);
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: chooseDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: save, child: const Text('Сохранить')),
        ],
      ),
    );
  }
}
