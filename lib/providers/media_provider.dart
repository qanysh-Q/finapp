import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/photo.dart';
import '../services/media_service.dart';

enum MediaStatus { loading, ready, offline }

/// Хранит фото, полученные из API, и следит за подключением к интернету.
class MediaProvider extends ChangeNotifier {
  MediaProvider({MediaService? service}) : _service = service ?? MediaService();

  final MediaService _service;
  final Map<String, Photo> _photos = {};
  Timer? _watchdog;
  bool _checking = false;

  MediaStatus status = MediaStatus.loading;

  String? url(String id) => _photos[id]?.url;

  Future<void> load() async {
    status = MediaStatus.loading;
    notifyListeners();
    try {
      final photos = await _service.fetchPhotos();
      _photos
        ..clear()
        ..addEntries(photos.map((photo) => MapEntry(photo.id, photo)));
      status = MediaStatus.ready;
    } catch (_) {
      status = MediaStatus.offline;
    }
    notifyListeners();
  }

  /// Каждые 6 секунд проверяет связь: пропала — показываем Retry,
  /// вернулась — сами загружаемся заново.
  void startWatching() {
    _watchdog?.cancel();
    _watchdog = Timer.periodic(const Duration(seconds: 6), (_) => _check());
  }

  Future<void> _check() async {
    if (_checking || status == MediaStatus.loading) return;
    _checking = true;
    final online = await _service.isReachable();
    _checking = false;
    if (status == MediaStatus.ready && !online) {
      status = MediaStatus.offline;
      notifyListeners();
    } else if (status == MediaStatus.offline && online) {
      await load();
    }
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    super.dispose();
  }
}
