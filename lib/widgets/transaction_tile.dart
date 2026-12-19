import 'package:flutter/material.dart';

import '../models/transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.item, this.onTap});
  final Transaction item;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final color = item.isIncome
        ? const Color(0xFF26745C)
        : Theme.of(context).colorScheme.onSurface;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(
          item.isIncome ? Icons.south_west : Icons.shopping_bag_outlined,
          size: 19,
        ),
      ),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(item.category),
      trailing: Text(
        '${item.isIncome ? '+' : '−'}${item.amount.toStringAsFixed(0)} тг',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
