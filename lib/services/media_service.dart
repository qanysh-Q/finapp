import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/photo.dart';

/// REST API с фотографиями приложения (Cloudflare Pages).
class MediaService {
  static const String baseUrl = 'https://finapp-narxoz-media.pages.dev/';
  static const Duration _timeout = Duration(seconds: 8);

  Uri _endpoint() => Uri.parse(baseUrl)
      .resolve('api/photos.json?t=${DateTime.now().millisecondsSinceEpoch}');

  Future<List<Photo>> fetchPhotos() async {
    final response = await http.get(_endpoint()).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Сервер ответил ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rows = data['photos'] as List<dynamic>;
    return rows
        .map((row) => Photo.fromJson(row as Map<String, dynamic>, baseUrl))
        .toList();
  }

  /// Быстрая проверка, что интернет и API доступны.
  Future<bool> isReachable() async {
    try {
      final response = await http.get(_endpoint()).timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
