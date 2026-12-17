import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final data = context.watch<FinanceProvider>(); final total = data.expenses;
    return Scaffold(appBar: AppBar(title: const Text('Аналитика'), automaticallyImplyLeading: false), body: ListView(padding: const EdgeInsets.all(22), children: [
      const Text('В этом месяце', style: TextStyle(fontSize: 14)), const SizedBox(height: 5), Text('${total.toStringAsFixed(0)} тг', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)), const SizedBox(height: 24),
      _CategoryRow(name: 'Покупки', amount: total * .56, share: .56, color: const Color(0xFF6A9B76)), _CategoryRow(name: 'Еда и кафе', amount: total * .29, share: .29, color: const Color(0xFFB8A36A)), _CategoryRow(name: 'Другое', amount: total * .15, share: .15, color: const Color(0xFF8A8DA6)),
      const SizedBox(height: 22), Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [const Icon(Icons.lightbulb_outline), const SizedBox(width: 12), Expanded(child: Text(total > 250000 ? 'Расходы превысили месячный ориентир. Проверьте крупные покупки.' : 'Хороший темп: расходы в пределах месячного ориентира.', style: const TextStyle(height: 1.4)))]))),
    ]));
  }
}
class _CategoryRow extends StatelessWidget { const _CategoryRow({required this.name, required this.amount, required this.share, required this.color}); final String name; final double amount; final double share; final Color color; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 20), child: Column(children: [Row(children: [Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600))), Text('${amount.toStringAsFixed(0)} тг')]), const SizedBox(height: 9), ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: share, minHeight: 8, color: color, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest))])); }
