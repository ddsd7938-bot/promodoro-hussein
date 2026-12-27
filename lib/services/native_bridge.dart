import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/app_models.dart';
import 'web_helper_stub.dart'
    if (dart.library.js_interop) 'web_helper_web.dart' as web_helper;

class PlatformBridgeInfo {
  final String platform;
  final bool supportsAlternateIcon;
  final bool supportsPinShortcut;
  final bool supportsAppLock;

  const PlatformBridgeInfo({
    required this.platform,
    required this.supportsAlternateIcon,
    required this.supportsPinShortcut,
    this.supportsAppLock = false,
  });
}

class NativeBridge {
  static const MethodChannel _channel = MethodChannel('com.husseinali.pomodoro/native');

  static Future<PlatformBridgeInfo> getPlatformInfo() async {
    if (kIsWeb) {
      return const PlatformBridgeInfo(
        platform: 'web',
        supportsAlternateIcon: true,
        supportsPinShortcut: false,
        supportsAppLock: false,
      );
    }
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('getPlatformInfo');
      if (res != null) {
        return PlatformBridgeInfo(
          platform: res['platform'] as String? ?? 'mobile',
          supportsAlternateIcon: res['supportsAlternateIcon'] as bool? ?? false,
          supportsPinShortcut: res['supportsPinShortcut'] as bool? ?? false,
          supportsAppLock: res['supportsAppLock'] as bool? ?? false,
        );
      }
    } catch (_) {}
    return PlatformBridgeInfo(
      platform: defaultTargetPlatform.name.toLowerCase(),
      supportsAlternateIcon: false,
      supportsPinShortcut: false,
      supportsAppLock: false,
    );
  }

  static Future<bool> setAppIcon(String iconId) async {
    if (kIsWeb) {
      await web_helper.updateWebIcon('assets/assets/icons/$iconId.png');
      return true;
    }
    try {
      final res = await _channel.invokeMethod<bool>('setAppIcon', {'iconId': iconId});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setWebCustomIconDataUri(String dataUri) async {
    if (kIsWeb && dataUri.isNotEmpty) {
      await web_helper.updateWebIcon(dataUri);
    }
  }

  static Future<bool> pinCustomShortcut({
    required String label,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageUrl,
    String shape = 'squircle',
  }) async {
    if (kIsWeb) return false;
    Uint8List? finalBytes = imageBytes;
    if ((finalBytes == null || finalBytes.isEmpty) &&
        imageUrl != null &&
        imageUrl.trim().isNotEmpty) {
      try {
        final resp = await http
            .get(Uri.parse(imageUrl.trim()))
            .timeout(const Duration(seconds: 8));
        if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
          finalBytes = resp.bodyBytes;
        }
      } catch (_) {}
    }
    try {
      final res = await _channel.invokeMethod<bool>('pinCustomShortcut', {
        'label': label,
        'imagePath': imagePath,
        'imageBytes': finalBytes,
        'shape': shape,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<List<InstalledAppEntry>> getInstalledApps() async {
    if (kIsWeb) return [];
    try {
      final raw = await _channel.invokeListMethod<dynamic>('getInstalledApps');
      if (raw == null) return [];
      return raw.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        return InstalledAppEntry(
          packageName: map['packageName'] as String? ?? '',
          appName: map['appName'] as String? ?? '',
          iconBytes: (map['iconBytes'] as Uint8List?)?.toList(),
        );
      }).where((e) => e.packageName.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<bool> isAccessibilityBlockerEnabled() async {
    if (kIsWeb) return false;
    try {
      return await _channel.invokeMethod<bool>('isAccessibilityBlockerEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAccessibilitySettings() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  static Future<void> syncAppLockState({
    required bool locked,
    required int endTimeMs,
    required List<String> packages,
    required bool hardLock,
    required String ownerName,
  }) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('syncAppLockState', {
        'locked': locked,
        'endTimeMs': endTimeMs,
        'packages': packages,
        'hardLock': hardLock,
        'ownerName': ownerName,
      });
    } catch (_) {}
  }

  static Future<int> getBlockedAttemptsCount() async {
    if (kIsWeb) return 0;
    try {
      return await _channel.invokeMethod<int>('getBlockedAttemptsCount') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> requestNotificationPermission() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('requestNotificationPermission');
    } catch (_) {}
  }

  static Future<void> scheduleNotification({
    required String title,
    required String body,
    required int delaySeconds,
  }) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('scheduleNotification', {
        'title': title,
        'body': body,
        'delaySeconds': delaySeconds,
      });
    } catch (_) {}
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) {
      await web_helper.triggerWebNotification(title, body);
      return;
    }
    try {
      await _channel.invokeMethod('showNotification', {
        'title': title,
        'body': body,
      });
    } catch (_) {}
  }

  static Future<void> cancelScheduledNotification() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('cancelScheduledNotification');
    } catch (_) {}
  }

  static Future<void> downloadExportFile(String filename, String content) async {
    await web_helper.downloadTextFile(filename, content);
  }

  static Future<String?> encodeBytesToDataUri(
    Uint8List bytes, {
    String mime = 'image/png',
  }) async {
    return web_helper.bytesToDataUri(bytes, mime: mime);
  }

  static String? createBlobUrl(Uint8List bytes, {String mime = 'audio/mpeg'}) {
    return web_helper.createBlobUrl(bytes, mime: mime);
  }
}
