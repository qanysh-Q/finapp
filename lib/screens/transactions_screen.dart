import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/finance_provider.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final searchController = TextEditingController();
  Timer? searchDelay;
  String query = '';

  @override
  void dispose() {
    searchDelay?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void updateSearch(String value) {
    searchDelay?.cancel();
    searchDelay = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => query = value.trim().toLowerCase());
    });
  }

  List<Transaction> filterTransactions(List<Transaction> items) {
    if (query.isEmpty) return items;
    return items.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.comment.toLowerCase().contains(query) ||
          item.tags.any((tag) => tag.toLowerCase().contains(query)) ||
          item.amount.toStringAsFixed(0).contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allItems = context.watch<FinanceProvider>().transactions;
    final items = filterTransactions(allItems);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Операции'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: searchController,
              onChanged: updateSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Название, категория, тег или сумма',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Очистить поиск',
                        onPressed: () {
                          searchDelay?.cancel();
                          searchController.clear();
                          setState(() => query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      allItems.isEmpty
                          ? 'Пока нет операций'
                          : 'Ничего не найдено',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          color: Theme.of(context).colorScheme.error,
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) async {
                          final originalIndex = allItems.indexOf(item);
                          await context
                              .read<FinanceProvider>()
                              .removeTransaction(item.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: const Text('Операция удалена'),
                                action: SnackBarAction(
                                  label: 'Отменить',
                                  onPressed: () => context
                                      .read<FinanceProvider>()
                                      .restoreTransaction(item, originalIndex),
                                ),
                              ),
                            );
                        },
                        child: TransactionTile(
                          item: item,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddTransactionScreen(transaction: item),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
