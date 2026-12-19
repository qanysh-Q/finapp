import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/finance_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/media_provider.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/connection_gate.dart';
import 'widgets/finapp_logo.dart';
import 'widgets/space_backdrop.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _BootApp());
  final prefs = await SharedPreferences.getInstance();
  final savedTheme = prefs.getString('themeId');
  final themeId = ThemePreset.all.any((preset) => preset.id == savedTheme)
      ? savedTheme!
      : 'among_us';
  await prefs.setString('themeId', themeId);
  final finance = FinanceProvider(prefs, themeId)..loadRates();
  final auth = AuthProvider(prefs, finance.switchProfile);
  await auth.restoreSession();
  final media = MediaProvider();
  await media.load();
  media.startWatching();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: finance),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: media),
      ],
      child: const FinApp(),
    ),
  );
}

class _BootApp extends StatelessWidget {
  const _BootApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.forPreset(ThemePreset.all.first),
    home: Scaffold(
      backgroundColor: const Color(0xFF080D18),
      body: SpaceBackdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FinAppLogo(size: 82, loading: true),
              const SizedBox(height: 18),
              Text(
                'Подготовка экипажа…',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .78),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              const SizedBox(
                width: 120,
                child: LinearProgressIndicator(minHeight: 3),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class FinApp extends StatelessWidget {
  const FinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final preset = ThemePreset.byId(context.watch<FinanceProvider>().themeId);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FinApp',
      themeMode: ThemeMode.light,
      theme: AppTheme.forPreset(preset),
      builder: (context, child) =>
          ConnectionGate(child: child ?? const SizedBox.shrink()),
      home: const MainScreen(),
    );
  }
}
