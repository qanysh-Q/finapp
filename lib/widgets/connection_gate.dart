import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/media_provider.dart';

/// Поверх всего приложения показывает экран «Нет соединения» с кнопкой Retry.
class ConnectionGate extends StatelessWidget {
  const ConnectionGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<MediaProvider>().status;
    return Stack(
      children: [
        child,
        if (status != MediaStatus.ready)
          Positioned.fill(
            child: _OfflinePanel(loading: status == MediaStatus.loading),
          ),
      ],
    );
  }
}

class _OfflinePanel extends StatelessWidget {
  const _OfflinePanel({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Material(
      color: const Color(0xF2070D18),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_off_rounded, size: 72, color: accent),
                  const SizedBox(height: 20),
                  const Text(
                    'Нет подключения к интернету',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Фото и курс валют загружаются из сети. '
                    'Проверь Wi‑Fi или мобильный интернет и попробуй снова.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .72),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: loading
                          ? null
                          : () => context.read<MediaProvider>().load(),
                      icon: loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded),
                      label: Text(
                        loading ? 'Подключение…' : 'Retry connection',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
