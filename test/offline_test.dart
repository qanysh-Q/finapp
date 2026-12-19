import 'package:finapp/providers/media_provider.dart';
import 'package:finapp/models/photo.dart';
import 'package:finapp/services/media_service.dart';
import 'package:finapp/widgets/connection_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeService extends MediaService {
  bool online = false;
  @override
  Future<List<Photo>> fetchPhotos() async {
    if (!online) throw Exception('offline');
    return [Photo.fromJson({'id': 'a', 'title': 'A', 'path': 'photos/a.jpg'}, MediaService.baseUrl)];
  }
  @override
  Future<bool> isReachable() async => online;
}

void main() {
  testWidgets('offline shows retry, retry recovers', (tester) async {
    final service = FakeService();
    final media = MediaProvider(service: service);
    await media.load();
    expect(media.status, MediaStatus.offline);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: media,
      child: MaterialApp(
        builder: (c, child) => ConnectionGate(child: child!),
        home: const Scaffold(body: Text('HOME')),
      ),
    ));
    expect(find.text('Retry connection'), findsOneWidget);
    service.online = true;
    await tester.tap(find.text('Retry connection'));
    await tester.pumpAndSettle();
    expect(find.text('Retry connection'), findsNothing);
    expect(media.url('a'), 'https://finapp-narxoz-media.pages.dev/photos/a.jpg');
  });
}
