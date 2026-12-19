import 'package:flutter/material.dart';

import 'remote_photo.dart';

class FinAppLogo extends StatefulWidget {
  const FinAppLogo({super.key, this.size = 42, this.loading = false});
  final double size;
  final bool loading;

  @override
  State<FinAppLogo> createState() => _FinAppLogoState();
}

class _FinAppLogoState extends State<FinAppLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.loading ? 1800 : 480),
    );
    if (widget.loading) _spin.repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _kick() {
    if (widget.loading) return;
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
              child: RemotePhoto(
                id: 'finapp_crew',
                fallback: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Colors.white,
                ),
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
