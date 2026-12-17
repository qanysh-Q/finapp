import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import 'transaction_tile.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  String money(double n) => n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
  @override
  Widget build(BuildContext context) {
    final data = context.watch<FinanceProvider>(); final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(22, 16, 22, 100), children: [
      Row(children: [const Expanded(child: Text('FinApp', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -0.7))), const Icon(Icons.account_circle_outlined)]),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: const Color(0xFF254F46), borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ОБЩИЙ БАЛАНС', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2)), const SizedBox(height: 9),
        FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: Text('${money(data.balance)} тг', style: const TextStyle(color: Colors.white, fontSize: 33, fontWeight: FontWeight.w700, letterSpacing: -1))),
        const SizedBox(height: 25), Row(children: [Expanded(child: _Stat(label: 'Доходы', amount: data.income, positive: true)), Expanded(child: _Stat(label: 'Расходы', amount: data.expenses, positive: false))]),
      ])),
      const SizedBox(height: 23),
      Row(children: [const Expanded(child: Text('Бюджет на месяц', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))), Text('${(data.expenses / 250000 * 100).clamp(0, 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700))]),
      const SizedBox(height: 11), ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: (data.expenses / 250000).clamp(0, 1), minHeight: 9, color: const Color(0xFF6A9B76), backgroundColor: theme.colorScheme.surfaceContainerHighest)),
      const SizedBox(height: 8), Text('Потрачено ${money(data.expenses)} тг из 250 000 тг', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor.withValues(alpha: .15))), child: Row(children: [const Icon(Icons.currency_exchange, size: 20), const SizedBox(width: 10), Expanded(child: Text(data.rateError ?? 'Курс USD / KZT')), if (data.loadingRate) const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) else if (data.usdRate != null) Text(data.usdRate!.toStringAsFixed(4), style: const TextStyle(fontWeight: FontWeight.w700)) else TextButton(onPressed: data.loadRates, child: const Text('Повторить'))])),
      const SizedBox(height: 25), const Row(children: [Expanded(child: Text('Последние операции', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))), Text('Недавние')]),
      ...data.transactions.take(4).map((t) => TransactionTile(item: t)),
    ]);
  }
}
class _Stat extends StatelessWidget { const _Stat({required this.label, required this.amount, required this.positive}); final String label; final double amount; final bool positive; @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)), const SizedBox(height: 5), FittedBox(alignment: Alignment.centerLeft, child: Text('${positive ? '+' : '−'}${amount.toStringAsFixed(0)} тг', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)))]); }
