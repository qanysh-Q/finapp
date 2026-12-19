import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/finance_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/main_screen.dart';
import 'screens/auth_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedTheme = prefs.getString('themeId');
  final themeId = ThemePreset.all.any((preset) => preset.id == savedTheme)
      ? savedTheme!
      : 'among_us';
  await prefs.setString('themeId', themeId);
  final finance = FinanceProvider(prefs, themeId)..loadRates();
  final auth = AuthProvider(prefs, finance.switchProfile);
  await auth.restoreSession();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: finance),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: const FinApp(),
    ),
  );
}

class FinApp extends StatelessWidget {
  const FinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final preset = ThemePreset.byId(context.watch<FinanceProvider>().themeId);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FinApp',
      themeMode: ThemeMode.light,
      theme: AppTheme.forPreset(preset),
      home: auth.isSignedIn ? const MainScreen() : const AuthScreen(),
    );
  }
}
