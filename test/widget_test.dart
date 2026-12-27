import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:promodoro_hussein/main.dart';
import 'package:promodoro_hussein/models/app_models.dart';

void main() {
  test('AppSettings serializes custom audio tracks and app locker settings cleanly', () {
    final original = AppSettings(
      focusMinutes: 45,
      shortBreakMinutes: 8,
      longBreakMinutes: 20,
      backgroundType: BackgroundType.internetUrl,
      backgroundUrl: 'https://example.com/bg.jpg',
      selectedIconId: 'obsidian_gold',
      ownerName: 'حسين علي',
      appLockEnabled: true,
      appLockHardMode: true,
      lockedAppPackages: const ['com.instagram.android', 'com.zhiliaoapp.musically'],
      customAlarmPath: '/data/custom_alarm.mp3',
      customAudioTracks: [
        CustomAudioTrack(
          id: 'aud_1',
          title: 'Study Lo-Fi',
          sourcePath: '/data/study.mp3',
          addedAt: DateTime(2026, 12, 27),
        ),
      ],
      activeCustomTrackId: 'aud_1',
    );
    final decoded = AppSettings.decode(original.encode());
    expect(decoded.focusMinutes, 45);
    expect(decoded.appLockEnabled, true);
    expect(decoded.appLockHardMode, true);
    expect(decoded.lockedAppPackages, ['com.instagram.android', 'com.zhiliaoapp.musically']);
    expect(decoded.customAudioTracks.length, 1);
    expect(decoded.customAudioTracks.first.title, 'Study Lo-Fi');
    expect(decoded.activeCustomTrackId, 'aud_1');
    expect(decoded.customAlarmPath, '/data/custom_alarm.mp3');
  });

  testWidgets('PromodoroHusseinApp opens AppBlockerScreen and Custom Music library cleanly',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PromodoroHusseinApp());
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('برومودورو'), findsWidgets);
    expect(find.text('حسين علي'), findsWidgets);
    expect(find.text('قفل التطبيقات'), findsOneWidget);

    // Open App Blocker Screen (tap top lock button or scroll card into view)
    await tester.ensureVisible(find.text('قفل التطبيقات'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('قفل التطبيقات'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('قفل التطبيقات أثناء الدراسة'), findsOneWidget);

    // Go back
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 200));

    // Navigate to Sounds tab and check custom music uploader
    await tester.tap(find.byIcon(Icons.graphic_eq_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('موسيقاك وملفاتك الصوتية الخاصة'), findsOneWidget);
    expect(find.text('إضافة ملف صوتي (MP3/WAV)'), findsOneWidget);
  });
}
