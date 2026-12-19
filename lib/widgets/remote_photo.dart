import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/media_provider.dart';

/// Адрес фото из API, либо null, если API ещё не ответил.
String? remotePhotoUrl(BuildContext context, String id) =>
    context.watch<MediaProvider?>()?.url(id);

/// Фон для BoxDecoration, загруженный из API.
DecorationImage? remoteDecoration(
  BuildContext context,
  String id, {
  BoxFit fit = BoxFit.cover,
  ColorFilter? colorFilter,
}) {
  final url = remotePhotoUrl(context, id);
  if (url == null) return null;
  return DecorationImage(
    image: NetworkImage(url),
    fit: fit,
    colorFilter: colorFilter,
    onError: (_, _) {},
  );
}

/// Картинка из API с плавным появлением.
class RemotePhoto extends StatelessWidget {
  const RemotePhoto({
    super.key,
    required this.id,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String id;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final url = remotePhotoUrl(context, id);
    final placeholder = SizedBox(
      width: width,
      height: height,
      child: fallback == null ? null : Center(child: fallback),
    );
    if (url == null) return placeholder;
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, loadedSync) => AnimatedOpacity(
        opacity: loadedSync || frame != null ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        child: child,
      ),
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
