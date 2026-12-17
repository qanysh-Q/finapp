import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<FinanceProvider>();
    return Scaffold(appBar: AppBar(title: const Text('Настройки'), automaticallyImplyLeading: false), body: ListView(padding: const EdgeInsets.all(18), children: [
      Card(child: SwitchListTile(title: const Text('Тёмная тема'), subtitle: const Text('Сохраняется на устройстве'), value: state.darkMode, onChanged: (_) => context.read<FinanceProvider>().toggleTheme(), secondary: const Icon(Icons.dark_mode_outlined))),
      const SizedBox(height: 12), const ListTile(leading: Icon(Icons.currency_exchange), title: Text('Основная валюта'), subtitle: Text('Казахстанский тенге (тг)')),
      const ListTile(leading: Icon(Icons.lock_outline), title: Text('Данные хранятся локально'), subtitle: Text('Операции остаются на этом устройстве')),
      const SizedBox(height: 18), Center(child: Text('FinApp · версия 1.0', style: TextStyle(color: Theme.of(context).hintColor))),
    ]));
  }
}
