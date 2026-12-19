import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  static const colors = [
    Color(0xFF6A9B76),
    Color(0xFFB8A36A),
    Color(0xFF8A8DA6),
    Color(0xFF7398A8),
  ];

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final byCategory = <String, double>{};

    for (final item in finance.transactions) {
      if (item.isIncome ||
          item.date.year != now.year ||
          item.date.month != now.month) {
        continue;
      }
      byCategory.update(
        item.category,
        (amount) => amount + item.amount,
        ifAbsent: () => item.amount,
      );
    }

    final categories = byCategory.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));
    final total = finance.monthlyExpenses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Аналитика'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text('Расходы за месяц'),
          const SizedBox(height: 5),
          Text(
            '${total.toStringAsFixed(0)} тг',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 24),
          if (categories.isEmpty)
            const Text('Расходов за этот месяц пока нет.')
          else
            for (var index = 0; index < categories.length; index++)
              _CategoryRow(
                name: categories[index].key,
                amount: categories[index].value,
                share: total == 0 ? 0 : categories[index].value / total,
                color: colors[index % colors.length],
              ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                total > FinanceProvider.monthlyBudget
                    ? 'Расходы превысили месячный бюджет.'
                    : 'Расходы в пределах месячного бюджета.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.name,
    required this.amount,
    required this.share,
    required this.color,
  });

  final String name;
  final double amount;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text('${amount.toStringAsFixed(0)} тг'),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: share.clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
          ),
        ),
      ],
    ),
  );
}
