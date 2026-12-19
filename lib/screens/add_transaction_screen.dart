import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/finance_provider.dart';
import '../widgets/space_backdrop.dart';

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

  Future<void> chooseCategory() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF101A2B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .72,
          child: Column(
            children: [
              const SizedBox(height: 14),
              Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 13),
                child: Row(
                  children: [
                    const Icon(Icons.radar_rounded, color: Color(0xFF55E5E2)),
                    const SizedBox(width: 9),
                    Text(
                      isIncome ? 'Выбери источник' : 'Выбери категорию',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  itemCount: TransactionCategories.forType(isIncome).length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .98,
                  ),
                  itemBuilder: (context, index) {
                    final value = TransactionCategories.forType(
                      isIncome,
                    )[index];
                    return _CategoryChoice(
                      name: value,
                      selected: value == category,
                      color: _categoryColor(index),
                      onTap: () => Navigator.pop(sheetContext, value),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && selected != null) setState(() => category = selected);
  }

  Color _categoryColor(int index) => const [
    Color(0xFF55E5E2),
    Color(0xFFFFCE57),
    Color(0xFFFF655D),
    Color(0xFF9FE56E),
    Color(0xFF7CBEFF),
    Color(0xFFBCA8FF),
  ][index % 6];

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
    final categoryColor = _categoryColor(
      TransactionCategories.forType(isIncome).indexOf(category),
    );
    return Scaffold(
      backgroundColor: const Color(0xFF080D18),
      appBar: AppBar(
        title: Text(
          widget.transaction == null ? 'Новая операция' : 'Изменить операцию',
        ),
      ),
      body: SpaceBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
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
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Сумма в тг',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Material(
                  color: const Color(0xE9121D2C),
                  borderRadius: BorderRadius.circular(17),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: chooseCategory,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: categoryColor.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              TransactionCategories.iconFor(category),
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'КАТЕГОРИЯ',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontSize: 9,
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  category,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.expand_more_rounded, color: categoryColor),
                        ],
                      ),
                    ),
                  ),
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
          ),
        ),
      ),
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.name,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? color.withValues(alpha: .18) : const Color(0xFF182438),
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: selected ? color : Colors.white10),
        ),
        padding: const EdgeInsets.all(9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              TransactionCategories.iconFor(name),
              style: const TextStyle(fontSize: 25),
            ),
            const SizedBox(height: 7),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: selected ? color : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
