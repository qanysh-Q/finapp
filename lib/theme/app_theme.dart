import 'package:flutter/material.dart';

class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.name,
    required this.mood,
    required this.icon,
    required this.seed,
    required this.isDark,
  });

  final String id;
  final String name;
  final String mood;
  final IconData icon;
  final Color seed;
  final bool isDark;

  static const all = <ThemePreset>[
    ThemePreset(
      id: 'real',
      name: 'Real Madrid',
      mood: 'Белая классика',
      icon: Icons.shield_outlined,
      seed: Color(0xFF3158A5),
      isDark: false,
    ),
    ThemePreset(
      id: 'barca',
      name: 'Barcelona',
      mood: 'Ночная арена',
      icon: Icons.sports_soccer,
      seed: Color(0xFF9E1B50),
      isDark: true,
    ),
    ThemePreset(
      id: 'messi',
      name: 'Messi',
      mood: 'Золото чемпиона',
      icon: Icons.star_rounded,
      seed: Color(0xFFBD8A28),
      isDark: false,
    ),
    ThemePreset(
      id: 'ronaldo',
      name: 'Ronaldo',
      mood: 'Чёрный × золото',
      icon: Icons.bolt_rounded,
      seed: Color(0xFFC49A43),
      isDark: true,
    ),
    ThemePreset(
      id: 'among_us',
      name: 'Among Us',
      mood: 'Космический экипаж',
      icon: Icons.rocket_launch_rounded,
      seed: Color(0xFF6555C7),
      isDark: true,
    ),
    ThemePreset(
      id: 'thrones',
      name: 'Game of Thrones',
      mood: 'Лёд и пламя',
      icon: Icons.local_fire_department_rounded,
      seed: Color(0xFF8A5440),
      isDark: true,
    ),
    ThemePreset(
      id: 'light',
      name: 'Светлая',
      mood: 'Спокойный минимализм',
      icon: Icons.wb_sunny_outlined,
      seed: Color(0xFF477763),
      isDark: false,
    ),
    ThemePreset(
      id: 'dark',
      name: 'Тёмная',
      mood: 'Мягкая ночная тема',
      icon: Icons.dark_mode_outlined,
      seed: Color(0xFF578A79),
      isDark: true,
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
      colorScheme: scheme,
      scaffoldBackgroundColor: preset.isDark
          ? const Color(0xFF111318)
          : const Color(0xFFF6F7FA),
      useMaterial3: true,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: preset.isDark
            ? const Color(0xFF111318)
            : const Color(0xFFF6F7FA),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: preset.isDark ? const Color(0xFF1B1E25) : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: preset.isDark ? const Color(0xFF171A20) : Colors.white,
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }
}
