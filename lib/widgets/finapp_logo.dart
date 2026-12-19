import 'package:flutter/material.dart';

class FinAppLogo extends StatefulWidget {
  const FinAppLogo({super.key, this.size = 42});
  final double size;

  @override
  State<FinAppLogo> createState() => _FinAppLogoState();
}

class _FinAppLogoState extends State<FinAppLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _kick() {
    _spin.forward(from: 0).then((_) => _spin.reverse());
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: _kick,
      child: AnimatedBuilder(
        animation: _spin,
        builder: (context, child) =>
            Transform.rotate(angle: _spin.value * 2 * 3.14159, child: child),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [color, Color.lerp(color, Colors.black, .32)!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.onPrimary
                  .withValues(alpha: .35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .24),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            Icons.sports_soccer_rounded,
            color: Theme.of(context).colorScheme.onPrimary,
            size: widget.size * .59,
          ),
        ),
      ),
    );
  }
}
