import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = context.watch<FinanceProvider>().transactions;
    return Scaffold(appBar: AppBar(title: const Text('Операции'), automaticallyImplyLeading: false), body: items.isEmpty ? const Center(child: Text('Пока нет операций')) : ListView.separated(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), itemCount: items.length, separatorBuilder: (context, index) => const Divider(height: 1), itemBuilder: (context, i) => TransactionTile(item: items[i])));
  }
}
