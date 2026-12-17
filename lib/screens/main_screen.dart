import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../widgets/home_tab.dart';
import 'transactions_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int index = 0;
  final pages = const [HomeTab(), TransactionsScreen(), InsightsScreen(), SettingsScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: index, children: pages)),
    floatingActionButton: index < 2 ? FloatingActionButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen())), child: const Icon(Icons.add)) : null,
    bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i), destinations: const [
      NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Обзор'), NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Операции'),
      NavigationDestination(icon: Icon(Icons.insights), label: 'Аналитика'), NavigationDestination(icon: Icon(Icons.tune), label: 'Настройки'),
    ]),
  );
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}
class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final title = TextEditingController(); final amount = TextEditingController(); bool income = false;
  @override
  void dispose() { title.dispose(); amount.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Новая операция')), body: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('Расход')), ButtonSegment(value: true, label: Text('Доход'))], selected: {income}, onSelectionChanged: (s) => setState(() => income = s.first)),
    const SizedBox(height: 24), TextField(controller: title, decoration: const InputDecoration(labelText: 'Название', border: OutlineInputBorder())),
    const SizedBox(height: 16), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Сумма в тг', border: OutlineInputBorder())),
    const Spacer(), FilledButton(onPressed: () { final value = double.tryParse(amount.text.replaceAll(',', '.')); if (title.text.trim().isEmpty || value == null || value <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Введите название и сумму больше нуля'))); return; } context.read<FinanceProvider>().addTransaction(title: title.text.trim(), amount: value, isIncome: income); Navigator.pop(context); }, child: const Text('Сохранить')),
  ])));
}
