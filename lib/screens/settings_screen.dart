import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FinanceProvider>();
    final profile = context.watch<AuthProvider>().current!;
    final selected = ThemePreset.byId(state.themeId);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  profile.id == 'guest'
                      ? Icons.radar_rounded
                      : Icons.person_rounded,
                  color: colors.primary,
                ),
              ),
              title: Text(
                profile.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                profile.id == 'guest'
                    ? 'Гостевой профиль · только на устройстве'
                    : profile.email,
              ),
              trailing: IconButton(
                tooltip: 'Выйти',
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Выйти из профиля?'),
                      content: const Text(
                        'Твои операции останутся сохранены на этом устройстве.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Остаться'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Выйти'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    await context.read<AuthProvider>().logout();
                  }
                },
                icon: const Icon(Icons.logout_rounded),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ThemeSpotlight(preset: selected),
          const SizedBox(height: 25),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Выбери свою атмосферу',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.3,
                  ),
                ),
              ),
              Text(
                '${ThemePreset.all.length} стилей',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 350
                  ? 1
                  : constraints.maxWidth > 700
                  ? 3
                  : 2;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ThemePreset.all.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 88,
                    ),
                    itemBuilder: (context, index) {
                      final preset = ThemePreset.all[index];
                      return _ThemeCard(
                        preset: preset,
                        selected: preset.id == state.themeId,
                        onTap: () async {
                          await context.read<FinanceProvider>().setTheme(
                            preset.id,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('Стиль «${preset.name}» включён'),
                                duration: const Duration(milliseconds: 900),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        },
                      );
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const _SettingsInfo(
            icon: Icons.currency_exchange_rounded,
            title: 'Основная валюта',
            subtitle: 'Казахстанский тенге · ₸',
          ),
          const SizedBox(height: 9),
          const _SettingsInfo(
            icon: Icons.lock_outline_rounded,
            title: 'Данные хранятся локально',
            subtitle: 'Операции остаются на этом устройстве',
          ),
          const SizedBox(height: 23),
          Center(
            child: Text(
              'FINAPP  ·  версия 1.0',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSpotlight extends StatelessWidget {
  const _ThemeSpotlight({required this.preset});
  final ThemePreset preset;

  @override
  Widget build(BuildContext context) {
    const foreground = Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(preset.wallpaper),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: .48),
            BlendMode.darken,
          ),
        ),
        gradient: LinearGradient(
          colors: [preset.seed.withValues(alpha: .68), const Color(0xCC08111F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: preset.seed.withValues(alpha: .23),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(preset.id),
            tween: Tween(begin: .65, end: 1),
            duration: const Duration(milliseconds: 560),
            curve: Curves.elasticOut,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: RotationTransition(
                turns: AlwaysStoppedAnimation((1 - scale) * .65),
                child: child,
              ),
            ),
            child: _Crest(
              icon: preset.icon,
              dark: preset.isDark,
              size: 55,
              accent: preset.seed,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ТВОЙ СТИЛЬ СЕЙЧАС',
                  style: TextStyle(
                    color: foreground.withValues(alpha: .72),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  preset.name,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  preset.mood,
                  style: TextStyle(
                    color: foreground.withValues(alpha: .76),
                    fontSize: 12,
                  ),
                ),
                Text(
                  preset.perk,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground.withValues(alpha: .82),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.auto_awesome_rounded,
            color: foreground.withValues(alpha: .85),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends StatefulWidget {
  const _ThemeCard({
    required this.preset,
    required this.selected,
    required this.onTap,
  });
  final ThemePreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ThemeCard> createState() => _ThemeCardState();
}

class _ThemeCardState extends State<_ThemeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final preset = widget.preset;
    const foreground = Colors.white;
    return AnimatedScale(
      scale: _pressed ? .96 : 1,
      duration: const Duration(milliseconds: 110),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: widget.onTap,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 230),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(preset.wallpaper),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: .62),
                  BlendMode.darken,
                ),
              ),
              gradient: LinearGradient(
                colors: [
                  preset.seed.withValues(alpha: .5),
                  const Color(0xB808111F),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.selected
                    ? preset.seed
                    : Theme.of(context).dividerColor.withValues(alpha: .24),
                width: widget.selected ? 2 : 1,
              ),
              boxShadow: widget.selected
                  ? [
                      BoxShadow(
                        color: preset.seed.withValues(alpha: .14),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                _Crest(
                  icon: preset.icon,
                  dark: preset.isDark,
                  size: 38,
                  accent: preset.seed,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        preset.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        preset.mood,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground.withValues(alpha: .62),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: preset.seed,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Crest extends StatelessWidget {
  const _Crest({
    required this.icon,
    required this.dark,
    required this.size,
    required this.accent,
  });
  final IconData icon;
  final bool dark;
  final double size;
  final Color accent;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [accent.withValues(alpha: .92), const Color(0xFF13243A)],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: .75),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(color: accent.withValues(alpha: .48), blurRadius: 14),
            ],
          ),
          child: ClipOval(
            child: Padding(
              padding: EdgeInsets.all(size * .12),
              child: Image.asset(
                'assets/branding/finapp_crew.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -1,
          child: Container(
            width: size * .38,
            height: size * .38,
            decoration: BoxDecoration(
              color: const Color(0xFF0C1728),
              shape: BoxShape.circle,
              border: Border.all(color: accent, width: 1.5),
            ),
            child: Icon(icon, size: size * .22, color: accent),
          ),
        ),
      ],
    ),
  );
}

class _SettingsInfo extends StatelessWidget {
  const _SettingsInfo({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
    ),
  );
}
