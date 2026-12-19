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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: false,
      onTap: _kick,
      child: Semantics(
        label: 'FinApp',
        button: true,
        child: AnimatedBuilder(
          animation: _spin,
          builder: (context, child) =>
              Transform.rotate(angle: _spin.value * 2 * 3.14159, child: child),
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.size * .31),
              border: Border.all(
                color: Colors.white.withValues(alpha: .65),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: .24),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.size * .29),
              child: Image.asset(
                'assets/branding/finapp_crew.png',
                width: widget.size,
                height: widget.size,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
