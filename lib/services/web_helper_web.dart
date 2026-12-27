// ignore: avoid_web_libraries_in_flutter
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

@JS('updateWebAppIcon')
external void _jsUpdateWebAppIcon(JSString href);

Future<void> updateWebIcon(String iconHref) async {
  try {
    _jsUpdateWebAppIcon(iconHref.toJS);
  } catch (_) {}
}

Future<void> triggerWebNotification(String title, String body) async {
  try {
    final permission = web.Notification.permission;
    if (permission == 'granted') {
      web.Notification(title, web.NotificationOptions(body: body));
    } else if (permission == 'default') {
      final result = await web.Notification.requestPermission().toDart;
      if (result.toDart == 'granted') {
        web.Notification(title, web.NotificationOptions(body: body));
      }
    }
  } catch (_) {}
}

Future<void> downloadTextFile(String filename, String content) async {
  try {
    final bytes = utf8.encode(content);
    final b64 = base64Encode(bytes);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = 'data:text/plain;charset=utf-8;base64,$b64';
    anchor.download = filename;
    anchor.click();
  } catch (_) {}
}

Future<String?> bytesToDataUri(Uint8List bytes, {String mime = 'image/png'}) async {
  return 'data:$mime;base64,${base64Encode(bytes)}';
}

String? createBlobUrl(Uint8List bytes, {String mime = 'audio/mpeg'}) {
  try {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: mime),
    );
    return web.URL.createObjectURL(blob);
  } catch (_) {
    return null;
  }
}
