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
  final comment = TextEditingController();
  final tags = TextEditingController();
  bool isIncome = false;
  bool saving = false;
  String category = TransactionCategories.expenses.first;
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final item = widget.transaction;
    if (item == null) return;
    title.text = item.title;
    amount.text = item.amount.toString();
    comment.text = item.comment;
    tags.text = item.tags.join(', ');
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
    comment.dispose();
    tags.dispose();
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
    if (saving) return;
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

    setState(() => saving = true);
    final provider = context.read<FinanceProvider>();
    final existing = widget.transaction;
    try {
      if (existing == null) {
        await provider.addTransaction(
          title: title.text.trim(),
          amount: value,
          isIncome: isIncome,
          category: category,
          date: date,
          comment: comment.text.trim(),
          tags: _parseTags(tags.text),
        );
      } else {
        await provider.updateTransaction(
          existing.copyWith(
            title: title.text.trim(),
            amount: value,
            isIncome: isIncome,
            category: category,
            date: date,
            comment: comment.text.trim(),
            tags: _parseTags(tags.text),
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось сохранить. Попробуй ещё раз.'),
        ),
      );
    }
  }

  List<String> _parseTags(String value) => value
      .split(RegExp(r'[,#\s]+'))
      .map((tag) => tag.trim())
      .where((tag) => tag.isNotEmpty)
      .toSet()
      .take(8)
      .toList();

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
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(
                      '${TransactionCategories.iconFor(item)}  $item',
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => category = value);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: comment,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Комментарий',
              hintText: 'Например, обед с друзьями',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: tags,
            decoration: const InputDecoration(
              labelText: 'Теги',
              hintText: 'дом, поездка, важно',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.tag_rounded),
            ),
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
          FilledButton(
            onPressed: saving ? null : save,
            child: saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}
