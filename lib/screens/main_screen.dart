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

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int index = 0;
  late final AnimationController _ballKick = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  final pages = const [
    HomeTab(),
    TransactionsScreen(),
    InsightsScreen(),
    SettingsScreen(),
  ];

  @override
  void dispose() {
    _ballKick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(index: index, children: pages),
    ),
    floatingActionButton: index < 2
        ? FloatingActionButton(
            heroTag: 'add-transaction',
            onPressed: () {
              _ballKick.forward(from: 0).then((_) => _ballKick.reverse());
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
              );
            },
            tooltip: 'Добавить операцию',
            child: AnimatedBuilder(
              animation: _ballKick,
              builder: (context, child) => Transform.rotate(
                angle: _ballKick.value * 6.28318,
                child: child,
              ),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.sports_soccer_rounded, size: 29),
                  Positioned(
                    right: -1,
                    bottom: -2,
                    child: Icon(Icons.add_circle, size: 15),
                  ),
                ],
              ),
            ),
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
