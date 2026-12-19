import 'package:flutter/material.dart';

class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.name,
    required this.mood,
    required this.perk,
    required this.icon,
    required this.seed,
    required this.isDark,
    required this.wallpaper,
  });

  final String id;
  final String name;
  final String mood;
  final String perk;
  final IconData icon;
  final Color seed;
  final bool isDark;
  final String wallpaper;

  static const all = <ThemePreset>[
    ThemePreset(
      id: 'among_us',
      name: 'Экипаж',
      mood: 'Космическая смена',
      perk: 'Собирает баланс, бюджет и расходы в одном отсеке.',
      icon: Icons.support_rounded,
      seed: Color(0xFF48DDE8),
      isDark: true,
      wallpaper: 'assets/backgrounds/nebula_field.jpg',
    ),
    ThemePreset(
      id: 'impostor_red',
      name: 'Самозванец',
      mood: 'Красная тревога',
      perk: 'Подсвечивает категории, где бюджет утекает быстрее.',
      icon: Icons.crisis_alert_rounded,
      seed: Color(0xFFFF5C5C),
      isDark: true,
      wallpaper: 'assets/backgrounds/crew_in_space.jpg',
    ),
    ThemePreset(
      id: 'engineer_yellow',
      name: 'Инженер',
      mood: 'Энергия задач',
      perk: 'Помогает разложить крупные траты по полочкам.',
      icon: Icons.build_circle_rounded,
      seed: Color(0xFFFFD15C),
      isDark: true,
      wallpaper: 'assets/backgrounds/nebula_field.jpg',
    ),
    ThemePreset(
      id: 'pilot_lime',
      name: 'Пилот',
      mood: 'Сигнал навигации',
      perk: 'Держит курс на цель и показывает недельный маршрут.',
      icon: Icons.radar_rounded,
      seed: Color(0xFF9DEA72),
      isDark: true,
      wallpaper: 'assets/backgrounds/crew_in_space.jpg',
    ),
  ];

  static ThemePreset byId(String id) =>
      all.firstWhere((preset) => preset.id == id, orElse: () => all.first);
}

class AppTheme {
  const AppTheme._();

  static ThemeData forPreset(ThemePreset preset) {
    final brightness = preset.isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: preset.seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme.copyWith(primary: preset.seed),
      scaffoldBackgroundColor: Colors.transparent,
      useMaterial3: true,
      fontFamily: 'Montserrat',
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF080D18),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF131D2E),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0D1523),
        indicatorColor: scheme.primaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF131D2E),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: .12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: .16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: preset.seed, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? preset.seed.withValues(alpha: .22)
                : const Color(0xFF131D2E),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: Colors.white.withValues(alpha: .15)),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
