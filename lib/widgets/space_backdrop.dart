import 'dart:math' as math;

import 'package:flutter/material.dart';

class SpaceBackdrop extends StatefulWidget {
  const SpaceBackdrop({
    super.key,
    required this.child,
    this.image = 'assets/backgrounds/nebula_field.jpg',
  });
  final Widget child;
  final String image;

  @override
  State<SpaceBackdrop> createState() => _SpaceBackdropState();
}

class _SpaceBackdropState extends State<SpaceBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(widget.image, fit: BoxFit.cover),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xDB07101F), Color(0xAD091629), Color(0xE8070D18)],
          ),
        ),
      ),
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _twinkle,
            builder: (context, _) =>
                CustomPaint(painter: _StarPainter(_twinkle.value)),
          ),
        ),
      ),
      widget.child,
    ],
  );
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.progress);
  final double progress;
  static final points = List<Offset>.generate(42, (index) {
    final random = math.Random(index * 37 + 19);
    return Offset(
      .025 + random.nextDouble() * .95,
      .035 + random.nextDouble() * .92,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final shimmer = (.5 + .5 * math.sin((progress * math.pi * 2) + i * 1.7));
      final radius = i % 9 == 0 ? 1.6 : .7 + shimmer * .55;
      final color = (i % 7 == 0 ? const Color(0xFF8CF6FF) : Colors.white)
          .withValues(alpha: .18 + shimmer * .5);
      canvas.drawCircle(
        Offset(point.dx * size.width, point.dy * size.height),
        radius,
        Paint()..color = color,
      );
      if (i % 13 == 0) {
        final center = Offset(point.dx * size.width, point.dy * size.height);
        final glow = Paint()
          ..color = color.withValues(alpha: .17)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawCircle(center, 5 + shimmer * 3, glow);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
