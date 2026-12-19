import 'package:flutter/material.dart';

import '../widgets/home_tab.dart';
import 'add_transaction_screen.dart';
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
  final pages = const [
    HomeTab(),
    TransactionsScreen(),
    InsightsScreen(),
    SettingsScreen(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(index: index, children: pages),
    ),
    floatingActionButton: index < 2
        ? FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
            ),
            child: const Icon(Icons.add),
          )
        : null,
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (i) => setState(() => index = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_rounded),
          label: 'Обзор',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long),
          label: 'Операции',
        ),
        NavigationDestination(icon: Icon(Icons.insights), label: 'Аналитика'),
        NavigationDestination(icon: Icon(Icons.tune), label: 'Настройки'),
      ],
    ),
  );
}
