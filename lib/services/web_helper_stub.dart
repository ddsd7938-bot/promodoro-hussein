import 'dart:typed_data';

Future<void> updateWebIcon(String iconHref) async {}

Future<void> triggerWebNotification(String title, String body) async {}

Future<void> downloadTextFile(String filename, String content) async {}

Future<String?> bytesToDataUri(Uint8List bytes, {String mime = 'image/png'}) async => null;

String? createBlobUrl(Uint8List bytes, {String mime = 'audio/mpeg'}) => null;
