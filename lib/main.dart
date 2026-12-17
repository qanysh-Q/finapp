import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/finance_provider.dart';
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final darkMode = prefs.getBool('darkMode') ?? false;
  runApp(ChangeNotifierProvider(
    create: (_) => FinanceProvider(prefs, darkMode)..loadRates(),
    child: const FinApp(),
  ));
}

class FinApp extends StatelessWidget {
  const FinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<FinanceProvider>().darkMode;
    const seed = Color(0xFF254F46);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FinApp',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed), scaffoldBackgroundColor: const Color(0xFFF7F8F6), useMaterial3: true, fontFamily: 'Roboto'),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark), useMaterial3: true),
      home: const MainScreen(),
    );
  }
}
