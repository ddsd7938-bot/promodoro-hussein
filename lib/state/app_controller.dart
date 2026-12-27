import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/app_models.dart';
import '../services/audio_engine.dart';
import '../services/io_helper_stub.dart'
    if (dart.library.io) '../services/io_helper_io.dart' as io_helper;
import '../services/native_bridge.dart';
import '../services/storage_service.dart';

class AppController extends ChangeNotifier with WidgetsBindingObserver {
  final StorageService _storage = StorageService();
  final AudioEngine audioEngine = AudioEngine();
  final ImagePicker _picker = ImagePicker();

  AppSettings _settings = const AppSettings();
  List<PomodoroTask> _tasks = [];
  List<SessionRecord> _sessions = [];
  PlatformBridgeInfo _platformInfo = const PlatformBridgeInfo(
    platform: 'unknown',
    supportsAlternateIcon: false,
    supportsPinShortcut: false,
  );

  // Timer runtime state
  TimerPhase _phase = TimerPhase.focus;
  bool _isRunning = false;
  int _remainingSeconds = 25 * 60;
  int _totalPhaseSeconds = 25 * 60;
  int _flowElapsedSeconds = 0;
  int _completedFocusRoundsInCycle = 0;
  DateTime? _phaseEndTime;
  DateTime? _flowSegmentStart;
  int _flowAccumulatedBase = 0;
  Timer? _ticker;
  int _lastTickSec = -1;
  bool _halfwayPlayed = false;

  String? _activeTaskId;
  bool _zenMode = false;
  int _strictDistractions = 0;
  bool _strictWarningPending = false;
  SessionRecord? _justCompletedSession;
  bool _isLoaded = false;
  int _earnedBreakSuggestionMinutes = 5;

  // App blocker runtime cache
  List<InstalledAppEntry> _installedApps = [];
  bool _loadingInstalledApps = false;
  bool _accessibilityEnabled = false;
  int _blockedAttemptsCount = 0;
  DateTime _lastAudioNotify = DateTime.fromMillisecondsSinceEpoch(0);

  AppSettings get settings => _settings;
  List<PomodoroTask> get tasks => List.unmodifiable(_tasks);
  List<SessionRecord> get sessions => List.unmodifiable(_sessions);
  PlatformBridgeInfo get platformInfo => _platformInfo;
  TimerPhase get phase => _phase;
  bool get isRunning => _isRunning;
  int get remainingSeconds => _remainingSeconds;
  int get totalPhaseSeconds => _totalPhaseSeconds;
  int get flowElapsedSeconds => _flowElapsedSeconds;
  int get completedFocusRoundsInCycle => _completedFocusRoundsInCycle;
  String? get activeTaskId => _activeTaskId;
  bool get zenMode => _zenMode;
  int get strictDistractions => _strictDistractions;
  bool get strictWarningPending => _strictWarningPending;
  SessionRecord? get justCompletedSession => _justCompletedSession;
  bool get isLoaded => _isLoaded;
  int get earnedBreakSuggestionMinutes => _earnedBreakSuggestionMinutes;
  List<InstalledAppEntry> get installedApps => List.unmodifiable(_installedApps);
  bool get loadingInstalledApps => _loadingInstalledApps;
  bool get accessibilityEnabled => _accessibilityEnabled;
  int get blockedAttemptsCount => _blockedAttemptsCount;

  bool get isAppLockCurrentlyActive =>
      _isRunning &&
      _phase == TimerPhase.focus &&
      _settings.appLockEnabled &&
      _settings.lockedAppPackages.isNotEmpty;

  CustomAudioTrack? get activeCustomTrack {
    if (_settings.customAudioTracks.isEmpty) return null;
    if (_settings.activeCustomTrackId != null) {
      try {
        return _settings.customAudioTracks
            .firstWhere((t) => t.id == _settings.activeCustomTrackId);
      } catch (_) {}
    }
    return _settings.customAudioTracks.first;
  }

  bool get isFlowtimeActive =>
      _settings.isFlowtimeMode && _phase == TimerPhase.focus;

  PomodoroTask? get activeTask {
    if (_activeTaskId == null) return null;
    try {
      return _tasks.firstWhere((t) => t.id == _activeTaskId);
    } catch (_) {
      return null;
    }
  }

  double get phaseProgress {
    if (isFlowtimeActive) {
      return ((_flowElapsedSeconds % 3600) / 3600).clamp(0.0, 1.0);
    }
    if (_totalPhaseSeconds <= 0) return 0.0;
    return (1.0 - (_remainingSeconds / _totalPhaseSeconds)).clamp(0.0, 1.0);
  }

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    audioEngine.onCustomStateChanged = () {
      final now = DateTime.now();
      if (now.difference(_lastAudioNotify).inMilliseconds > 350 ||
          !audioEngine.isCustomPlaying) {
        _lastAudioNotify = now;
        notifyListeners();
      }
    };
    audioEngine.onCustomTrackEnded = () {
      if (!_settings.loopCustomMusic && _settings.customAudioTracks.length > 1) {
        playNextCustomTrack();
      }
    };

    _settings = await _storage.loadSettings();
    _tasks = await _storage.loadTasks();
    _sessions = await _storage.loadSessions();
    final initialized = await _storage.isInitialized();

    if (!initialized && _tasks.isEmpty) {
      _tasks = [
        PomodoroTask(
          id: 't_1',
          title: 'جلسة تركيز ومراجعة مركزة',
          notes: 'تقسيم المادة إلى نقاط أساسية واختبار الفهم',
          categoryId: 'study',
          priority: TaskPriority.high,
          estimatedPomodoros: 4,
          createdAt: DateTime.now(),
        ),
        PomodoroTask(
          id: 't_2',
          title: 'قراءة فصل جديد وتلخيصه',
          categoryId: 'reading',
          priority: TaskPriority.medium,
          estimatedPomodoros: 2,
          createdAt: DateTime.now(),
        ),
        PomodoroTask(
          id: 't_3',
          title: 'ترتيب المهام والأهداف الأسبوعية',
          categoryId: 'personal',
          priority: TaskPriority.normal,
          estimatedPomodoros: 1,
          createdAt: DateTime.now(),
        ),
      ];
      await _storage.saveTasks(_tasks);
      await _storage.markInitialized();
    }

    if (_tasks.isNotEmpty) {
      final firstOpen = _tasks.where((t) => !t.isCompleted).toList();
      _activeTaskId = firstOpen.isNotEmpty ? firstOpen.first.id : _tasks.first.id;
    }

    _resetPhaseDurationOnly(TimerPhase.focus);
    await _loadLocalImageCaches();
    _platformInfo = await NativeBridge.getPlatformInfo();
    await refreshBlockerStatus();
    await _syncNativeAppLock();
    _isLoaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    audioEngine.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_isRunning &&
          _phase == TimerPhase.focus &&
          _settings.strictFocusMode) {
        _strictDistractions++;
        _strictWarningPending = true;
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_isRunning) {
        _syncFromWallClock();
      }
      refreshBlockerStatus();
      notifyListeners();
    }
  }

  void dismissStrictWarning() {
    _strictWarningPending = false;
    notifyListeners();
  }

  void toggleZenMode([bool? force]) {
    _zenMode = force ?? !_zenMode;
    notifyListeners();
  }

  void clearCompletedModal() {
    _justCompletedSession = null;
    notifyListeners();
  }

  // ---- TIMER CONTROLS ----

  void _resetPhaseDurationOnly(TimerPhase targetPhase) {
    _phase = targetPhase;
    _halfwayPlayed = false;
    _lastTickSec = -1;
    if (targetPhase == TimerPhase.focus) {
      if (_settings.isFlowtimeMode) {
        _totalPhaseSeconds = 0;
        _remainingSeconds = 0;
        _flowElapsedSeconds = 0;
        _flowAccumulatedBase = 0;
      } else {
        _totalPhaseSeconds = _settings.focusMinutes * 60;
        _remainingSeconds = _totalPhaseSeconds;
      }
    } else if (targetPhase == TimerPhase.shortBreak) {
      final mins = _settings.isFlowtimeMode
          ? _earnedBreakSuggestionMinutes
          : _settings.shortBreakMinutes;
      _totalPhaseSeconds = mins * 60;
      _remainingSeconds = _totalPhaseSeconds;
    } else {
      _totalPhaseSeconds = _settings.longBreakMinutes * 60;
      _remainingSeconds = _totalPhaseSeconds;
    }
  }

  Future<void> toggleStartPause() async {
    if (_isRunning) {
      await pauseTimer();
    } else {
      await startTimer();
    }
  }

  Future<void> startTimer() async {
    if (_isRunning) return;
    _isRunning = true;
    _justCompletedSession = null;

    if (isFlowtimeActive) {
      _flowSegmentStart = DateTime.now();
      _flowAccumulatedBase = _flowElapsedSeconds;
    } else {
      if (_remainingSeconds <= 0) {
        _resetPhaseDurationOnly(_phase);
      }
      _phaseEndTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
      if (_settings.notificationsEnabled) {
        final isAr = _settings.languageCode == 'ar';
        final title = _phase == TimerPhase.focus
            ? (isAr ? 'اكتملت جلسة التركيز! 🎯' : 'Focus Session Complete! 🎯')
            : (isAr ? 'انتهت الاستراحة ⚡' : 'Break Finished ⚡');
        final body = _phase == TimerPhase.focus
            ? (isAr
                ? 'أحسنت يا ${_settings.ownerName}! حان وقت الاستراحة.'
                : 'Great work! Time to take a break.')
            : (isAr
                ? 'استعد لجلسة تركيز جديدة الآن.'
                : 'Ready for your next focus session.');
        NativeBridge.scheduleNotification(
          title: title,
          body: body,
          delaySeconds: _remainingSeconds,
        );
      }
    }

    _syncWakelock();
    _syncAmbientAudio();
    await _syncNativeAppLock();

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      _syncFromWallClock();
    });
    if (_settings.vibrateEnabled) {
      HapticFeedback.lightImpact();
    }
    notifyListeners();
  }

  Future<void> pauseTimer() async {
    if (!_isRunning) return;
    _syncFromWallClock();
    _isRunning = false;
    _ticker?.cancel();
    _phaseEndTime = null;
    if (isFlowtimeActive) {
      _flowAccumulatedBase = _flowElapsedSeconds;
      _flowSegmentStart = null;
    }
    await NativeBridge.cancelScheduledNotification();
    _syncWakelock();
    _syncAmbientAudio();
    await _syncNativeAppLock();
    if (_settings.vibrateEnabled) {
      HapticFeedback.selectionClick();
    }
    notifyListeners();
  }

  Future<void> resetTimer() async {
    _isRunning = false;
    _ticker?.cancel();
    _phaseEndTime = null;
    _flowSegmentStart = null;
    _resetPhaseDurationOnly(_phase);
    await NativeBridge.cancelScheduledNotification();
    _syncWakelock();
    _syncAmbientAudio();
    await _syncNativeAppLock();
    notifyListeners();
  }

  Future<void> skipPhase() async {
    await pauseTimer();
    final next = _nextPhaseAfter(_phase);
    _resetPhaseDurationOnly(next);
    await _syncNativeAppLock();
    notifyListeners();
  }

  Future<void> selectPhaseManually(TimerPhase target) async {
    await pauseTimer();
    _resetPhaseDurationOnly(target);
    await _syncNativeAppLock();
    notifyListeners();
  }

  void adjustTimeSeconds(int deltaSeconds) {
    if (isFlowtimeActive) return;
    final nextRem = (_remainingSeconds + deltaSeconds).clamp(60, 180 * 60);
    _remainingSeconds = nextRem;
    if (_remainingSeconds > _totalPhaseSeconds) {
      _totalPhaseSeconds = _remainingSeconds;
    }
    if (_isRunning) {
      _phaseEndTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
      _syncNativeAppLock();
      if (_settings.notificationsEnabled) {
        final isAr = _settings.languageCode == 'ar';
        NativeBridge.scheduleNotification(
          title: isAr ? 'برومودورو — اكتملت الجلسة' : 'Promodoro — Complete',
          body: isAr ? 'انتهى الوقت المحدد!' : 'Time is up!',
          delaySeconds: _remainingSeconds,
        );
      }
    }
    notifyListeners();
  }

  Future<void> finishFlowtimeSession() async {
    if (!isFlowtimeActive) return;
    _syncFromWallClock();
    final elapsed = max(60, _flowElapsedSeconds);
    _isRunning = false;
    _ticker?.cancel();
    _flowSegmentStart = null;
    _earnedBreakSuggestionMinutes = max(1, (elapsed / 60 / 5).round());
    await _completeCurrentPhase(loggedSeconds: elapsed);
  }

  void _syncFromWallClock() {
    if (!_isRunning) return;
    if (isFlowtimeActive) {
      if (_flowSegmentStart != null) {
        _flowElapsedSeconds =
            _flowAccumulatedBase + DateTime.now().difference(_flowSegmentStart!).inSeconds;
        if (_settings.tickSoundEnabled && _flowElapsedSeconds != _lastTickSec) {
          _lastTickSec = _flowElapsedSeconds;
          audioEngine.playTick();
        }
        notifyListeners();
      }
      return;
    }

    if (_phaseEndTime == null) return;
    final diff = _phaseEndTime!.difference(DateTime.now()).inSeconds;
    final clamped = max(0, diff);

    if (clamped != _remainingSeconds) {
      _remainingSeconds = clamped;

      if (_settings.tickSoundEnabled && _remainingSeconds > 0 && _remainingSeconds != _lastTickSec) {
        _lastTickSec = _remainingSeconds;
        audioEngine.playTick();
      }

      if (_settings.halfwayChimeEnabled &&
          !_halfwayPlayed &&
          _totalPhaseSeconds >= 120 &&
          _remainingSeconds <= _totalPhaseSeconds ~/ 2) {
        _halfwayPlayed = true;
        audioEngine.playAlarm('chime_gentle', _settings.alarmVolume * 0.65);
      }

      if (_remainingSeconds <= 0) {
        _completeCurrentPhase(loggedSeconds: _totalPhaseSeconds);
      } else {
        notifyListeners();
      }
    }
  }

  TimerPhase _nextPhaseAfter(TimerPhase current) {
    if (current == TimerPhase.focus) {
      final nextRound = _completedFocusRoundsInCycle + 1;
      if (nextRound >= _settings.sessionsBeforeLongBreak) {
        return TimerPhase.longBreak;
      }
      return TimerPhase.shortBreak;
    }
    return TimerPhase.focus;
  }

  Future<void> _completeCurrentPhase({required int loggedSeconds}) async {
    _isRunning = false;
    _ticker?.cancel();
    _phaseEndTime = null;
    _flowSegmentStart = null;
    await NativeBridge.cancelScheduledNotification();
    await _syncNativeAppLock();

    final completedPhase = _phase;
    final task = activeTask;

    final record = SessionRecord(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      phase: completedPhase,
      durationSeconds: loggedSeconds,
      completedAt: DateTime.now(),
      taskId: task?.id,
      taskTitle: task?.title,
      categoryId: task?.categoryId ?? 'study',
    );

    _sessions.insert(0, record);
    await _storage.saveSessions(_sessions);

    if (completedPhase == TimerPhase.focus) {
      _completedFocusRoundsInCycle++;
      if (task != null) {
        final idx = _tasks.indexWhere((t) => t.id == task.id);
        if (idx != -1) {
          _tasks[idx] = _tasks[idx].copyWith(
            completedPomodoros: _tasks[idx].completedPomodoros + 1,
          );
          await _storage.saveTasks(_tasks);
        }
      }
    } else if (completedPhase == TimerPhase.longBreak) {
      _completedFocusRoundsInCycle = 0;
    }

    _justCompletedSession = record;

    // Sound + Vibration + Notification
    audioEngine.playAlarm(
      _settings.alarmSoundId,
      _settings.alarmVolume,
      customAlarmPath: _settings.customAlarmPath,
    );
    if (_settings.vibrateEnabled) {
      HapticFeedback.heavyImpact();
    }
    if (_settings.notificationsEnabled) {
      final isAr = _settings.languageCode == 'ar';
      NativeBridge.showNotification(
        title: completedPhase == TimerPhase.focus
            ? (isAr ? 'اكتملت جلسة التركيز! 🔥' : 'Focus Complete! 🔥')
            : (isAr ? 'انتهت الاستراحة ⚡' : 'Break Complete ⚡'),
        body: isAr ? 'أحسنت يا ${_settings.ownerName}' : 'Great progress!',
      );
    }

    final nextPhase = _nextPhaseAfter(completedPhase);
    _resetPhaseDurationOnly(nextPhase);
    _syncWakelock();
    _syncAmbientAudio();
    await _syncNativeAppLock();

    final shouldAutoStart =
        (completedPhase == TimerPhase.focus && _settings.autoStartBreak) ||
            (completedPhase != TimerPhase.focus && _settings.autoStartFocus);

    notifyListeners();

    if (shouldAutoStart) {
      await Future.delayed(const Duration(milliseconds: 600));
      await startTimer();
    }
  }

  Future<void> updateSessionFeedback(String sessionId, {String? mood, String? note}) async {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;
    final old = _sessions[idx];
    _sessions[idx] = SessionRecord(
      id: old.id,
      phase: old.phase,
      durationSeconds: old.durationSeconds,
      completedAt: old.completedAt,
      taskId: old.taskId,
      taskTitle: old.taskTitle,
      categoryId: old.categoryId,
      mood: mood ?? old.mood,
      note: note ?? old.note,
    );
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  Future<void> addManualSession({
    required int minutes,
    required String categoryId,
    String? taskTitle,
    DateTime? when,
  }) async {
    final rec = SessionRecord(
      id: 'manual_${DateTime.now().millisecondsSinceEpoch}',
      phase: TimerPhase.focus,
      durationSeconds: minutes * 60,
      completedAt: when ?? DateTime.now(),
      taskTitle: taskTitle,
      categoryId: categoryId,
      mood: 'good',
    );
    _sessions.insert(0, rec);
    _sessions.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  // ---- PRESETS & SETTINGS ----

  Future<void> applyTimerPreset(TimerPreset preset) async {
    await pauseTimer();
    if (preset.isFlowtime) {
      await updateSettings((s) => s.copyWith(
            activePresetId: preset.id,
            isFlowtimeMode: true,
          ));
    } else {
      await updateSettings((s) => s.copyWith(
            activePresetId: preset.id,
            isFlowtimeMode: false,
            focusMinutes: preset.focusMinutes,
            shortBreakMinutes: preset.shortBreakMinutes,
            longBreakMinutes: preset.longBreakMinutes,
            sessionsBeforeLongBreak: preset.rounds,
          ));
    }
    _resetPhaseDurationOnly(TimerPhase.focus);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings Function(AppSettings) updater) async {
    _settings = updater(_settings);
    await _storage.saveSettings(_settings);
    if (!_isRunning && !_settings.isFlowtimeMode) {
      _resetPhaseDurationOnly(_phase);
    }
    _syncWakelock();
    _syncAmbientAudio();
    await _syncNativeAppLock();
    notifyListeners();
  }

  void _syncWakelock() {
    try {
      if (_isRunning && _settings.keepScreenAwake) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    } catch (_) {}
  }

  void _syncAmbientAudio() {
    final inFocus = _isRunning && _phase == TimerPhase.focus;
    final shouldPlayAmbient = !_settings.playAmbientOnlyInFocus || inFocus;
    audioEngine.syncMix(_settings.activeSoundVolumes, shouldPlay: shouldPlayAmbient);

    if (_settings.playCustomMusicOnlyInFocus) {
      final track = activeCustomTrack;
      if (inFocus && track != null && !audioEngine.isCustomPlaying) {
        audioEngine.playCustomTrack(
          track,
          volume: _settings.customMusicVolume,
          loopSingle: _settings.loopCustomMusic,
        );
      } else if (!inFocus && audioEngine.isCustomPlaying) {
        audioEngine.pauseCustomTrack();
      }
    }
  }

  // ---- NATIVE APP BLOCKER ----

  Future<void> _syncNativeAppLock() async {
    if (!_platformInfo.supportsAppLock) return;
    final active = isAppLockCurrentlyActive;
    final endMs = active
        ? (isFlowtimeActive
            ? -1
            : (_phaseEndTime?.millisecondsSinceEpoch ??
                DateTime.now().add(Duration(seconds: _remainingSeconds)).millisecondsSinceEpoch))
        : 0;
    await NativeBridge.syncAppLockState(
      locked: active,
      endTimeMs: endMs,
      packages: _settings.lockedAppPackages,
      hardLock: _settings.appLockHardMode,
      ownerName: _settings.ownerName,
    );
  }

  Future<void> refreshBlockerStatus() async {
    if (!_platformInfo.supportsAppLock) return;
    _accessibilityEnabled = await NativeBridge.isAccessibilityBlockerEnabled();
    _blockedAttemptsCount = await NativeBridge.getBlockedAttemptsCount();
    notifyListeners();
  }

  Future<void> loadInstalledApps({bool force = false}) async {
    if (!_platformInfo.supportsAppLock) return;
    if (_installedApps.isNotEmpty && !force) return;
    _loadingInstalledApps = true;
    notifyListeners();
    _installedApps = await NativeBridge.getInstalledApps();
    _loadingInstalledApps = false;
    notifyListeners();
  }

  Future<bool> toggleLockedPackage(String packageName) async {
    if (isAppLockCurrentlyActive && _settings.appLockHardMode) {
      return false;
    }
    final list = List<String>.from(_settings.lockedAppPackages);
    if (list.contains(packageName)) {
      list.remove(packageName);
    } else {
      list.add(packageName);
    }
    await updateSettings((s) => s.copyWith(lockedAppPackages: list));
    return true;
  }

  // ---- CUSTOM AUDIO & MUSIC LIBRARY ----

  Future<int> pickCustomAudioFiles() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac', 'opus'],
      );
      if (files.isEmpty) return 0;

      final updated = List<CustomAudioTrack>.from(_settings.customAudioTracks);
      int added = 0;

      for (final f in files) {
        final rawName = f.name;
        final title = rawName.contains('.')
            ? rawName.substring(0, rawName.lastIndexOf('.'))
            : rawName;
        final ext = rawName.contains('.')
            ? rawName.split('.').last.toLowerCase()
            : 'mp3';
        final mime = ext == 'wav'
            ? 'audio/wav'
            : (ext == 'm4a' || ext == 'aac'
                ? 'audio/mp4'
                : (ext == 'ogg' ? 'audio/ogg' : 'audio/mpeg'));
        final id = 'aud_${DateTime.now().microsecondsSinceEpoch}_$added';

        String storedPath = '';
        if (kIsWeb) {
          final bytes = await f.readAsBytes();
          if (bytes.isNotEmpty) {
            storedPath = NativeBridge.createBlobUrl(bytes, mime: mime) ?? '';
          }
        } else {
          final bytes = await f.readAsBytes();
          storedPath = await io_helper.saveLocalAudioFile(
            filename: '$id.$ext',
            bytes: bytes,
            sourcePath: f.path,
          );
        }

        if (storedPath.isNotEmpty) {
          updated.add(CustomAudioTrack(
            id: id,
            title: title,
            sourcePath: storedPath,
            isUrl: kIsWeb,
            mime: mime,
            addedAt: DateTime.now(),
          ));
          added++;
        }
      }

      if (added > 0) {
        final nextActive = _settings.activeCustomTrackId ?? updated.first.id;
        await updateSettings((s) => s.copyWith(
              customAudioTracks: updated,
              activeCustomTrackId: nextActive,
            ));
      }
      return added;
    } catch (_) {
      return 0;
    }
  }

  Future<void> addCustomAudioUrl(String title, String url) async {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return;
    final cleanTitle = title.trim().isEmpty
        ? Uri.tryParse(cleanUrl)?.pathSegments.lastWhere(
              (e) => e.isNotEmpty,
              orElse: () => 'مقطع صوتي من الإنترنت',
            ) ??
            'مقطع صوتي'
        : title.trim();
    final track = CustomAudioTrack(
      id: 'aud_${DateTime.now().microsecondsSinceEpoch}',
      title: cleanTitle,
      sourcePath: cleanUrl,
      isUrl: true,
      addedAt: DateTime.now(),
    );
    final updated = List<CustomAudioTrack>.from(_settings.customAudioTracks)..add(track);
    await updateSettings((s) => s.copyWith(
          customAudioTracks: updated,
          activeCustomTrackId: _settings.activeCustomTrackId ?? track.id,
        ));
  }

  Future<void> selectAndPlayCustomTrack(String id) async {
    final matches = _settings.customAudioTracks.where((t) => t.id == id);
    if (matches.isEmpty) return;
    final track = matches.first;
    await updateSettings((s) => s.copyWith(activeCustomTrackId: id));
    await audioEngine.playCustomTrack(
      track,
      volume: _settings.customMusicVolume,
      loopSingle: _settings.loopCustomMusic,
    );
    notifyListeners();
  }

  Future<void> togglePlayPauseCustomTrack() async {
    final track = activeCustomTrack;
    if (track == null) return;
    if (audioEngine.isCustomPlaying) {
      await audioEngine.pauseCustomTrack();
    } else {
      await audioEngine.playCustomTrack(
        track,
        volume: _settings.customMusicVolume,
        loopSingle: _settings.loopCustomMusic,
      );
    }
    notifyListeners();
  }

  Future<void> playNextCustomTrack() async {
    final list = _settings.customAudioTracks;
    if (list.isEmpty) return;
    final idx = list.indexWhere((t) => t.id == _settings.activeCustomTrackId);
    final nextIdx = idx == -1 ? 0 : (idx + 1) % list.length;
    await selectAndPlayCustomTrack(list[nextIdx].id);
  }

  Future<void> playPrevCustomTrack() async {
    final list = _settings.customAudioTracks;
    if (list.isEmpty) return;
    final idx = list.indexWhere((t) => t.id == _settings.activeCustomTrackId);
    final prevIdx = idx <= 0 ? list.length - 1 : idx - 1;
    await selectAndPlayCustomTrack(list[prevIdx].id);
  }

  Future<void> setCustomMusicVolume(double volume) async {
    await audioEngine.setCustomVolume(volume);
    await updateSettings((s) => s.copyWith(customMusicVolume: volume.clamp(0.0, 1.0)));
  }

  Future<void> setLoopCustomMusic(bool loop) async {
    await audioEngine.setCustomLoop(loop);
    await updateSettings((s) => s.copyWith(loopCustomMusic: loop));
  }

  Future<void> removeCustomAudioTrack(String id) async {
    final list = List<CustomAudioTrack>.from(_settings.customAudioTracks);
    final targetIdx = list.indexWhere((t) => t.id == id);
    if (targetIdx == -1) return;
    final removed = list.removeAt(targetIdx);
    if (!removed.isUrl && !kIsWeb) {
      await io_helper.deleteLocalFile(removed.sourcePath);
    }
    if (_settings.activeCustomTrackId == id) {
      await audioEngine.stopCustomTrack();
    }
    final resetAlarm = _settings.customAlarmPath == removed.sourcePath;
    await updateSettings((s) => s.copyWith(
          customAudioTracks: list,
          activeCustomTrackId: _settings.activeCustomTrackId == id
              ? (list.isNotEmpty ? list.first.id : null)
              : _settings.activeCustomTrackId,
          clearActiveCustomTrackId: _settings.activeCustomTrackId == id && list.isEmpty,
          customAlarmPath: resetAlarm ? '' : _settings.customAlarmPath,
        ));
  }

  Future<void> setCustomAsAlarm(CustomAudioTrack track) async {
    await updateSettings((s) => s.copyWith(customAlarmPath: track.sourcePath));
    await audioEngine.playAlarm(
      _settings.alarmSoundId,
      _settings.alarmVolume,
      customAlarmPath: track.sourcePath,
    );
  }

  Future<void> clearCustomAlarm() async {
    await updateSettings((s) => s.copyWith(customAlarmPath: ''));
  }

  // ---- SOUNDSCAPE MIXER ----

  Future<void> setSoundVolume(String trackId, double volume) async {
    final map = Map<String, double>.from(_settings.activeSoundVolumes);
    if (volume <= 0.01) {
      map.remove(trackId);
    } else {
      map[trackId] = volume.clamp(0.0, 1.0);
    }
    await updateSettings((s) => s.copyWith(activeSoundVolumes: map));
  }

  Future<void> toggleMuteAllSounds() async {
    audioEngine.setMuted(
      !audioEngine.isMuted,
      _settings.activeSoundVolumes,
      shouldPlay: !_settings.playAmbientOnlyInFocus ||
          (_isRunning && _phase == TimerPhase.focus),
    );
    notifyListeners();
  }

  Future<void> clearAllAmbientSounds() async {
    await updateSettings((s) => s.copyWith(activeSoundVolumes: {}));
  }

  Future<void> applySoundPreset(SoundMixPreset preset) async {
    await updateSettings((s) => s.copyWith(
          activeSoundVolumes: Map<String, double>.from(preset.volumes),
        ));
  }

  Future<void> saveCurrentAsSoundPreset(String name) async {
    if (_settings.activeSoundVolumes.isEmpty) return;
    final list = List<SoundMixPreset>.from(_settings.savedSoundPresets);
    list.add(SoundMixPreset(
      id: 'mix_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      volumes: Map<String, double>.from(_settings.activeSoundVolumes),
    ));
    await updateSettings((s) => s.copyWith(savedSoundPresets: list));
  }

  // ---- TASKS ----

  void selectActiveTask(String? taskId) {
    _activeTaskId = taskId;
    notifyListeners();
  }

  Future<void> addTask({
    required String title,
    String notes = '',
    String categoryId = 'study',
    TaskPriority priority = TaskPriority.medium,
    int estimatedPomodoros = 4,
    List<String> subTaskTitles = const [],
  }) async {
    final task = PomodoroTask(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      notes: notes,
      categoryId: categoryId,
      priority: priority,
      estimatedPomodoros: estimatedPomodoros,
      subTasks: subTaskTitles
          .where((e) => e.trim().isNotEmpty)
          .map((e) => SubTask(
                id: 'sub_${DateTime.now().microsecondsSinceEpoch}_${e.hashCode}',
                title: e.trim(),
              ))
          .toList(),
      createdAt: DateTime.now(),
    );
    _tasks.insert(0, task);
    _activeTaskId ??= task.id;
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> updateTask(PomodoroTask updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _tasks[idx] = updated;
      await _storage.saveTasks(_tasks);
      notifyListeners();
    }
  }

  Future<void> toggleTaskCompleted(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(isCompleted: !_tasks[idx].isCompleted);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> toggleSubTask(String taskId, String subId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final subs = _tasks[idx]
        .subTasks
        .map((s) => s.id == subId ? s.copyWith(done: !s.done) : s)
        .toList();
    _tasks[idx] = _tasks[idx].copyWith(subTasks: subs);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    if (_activeTaskId == id) {
      _activeTaskId = _tasks.isNotEmpty ? _tasks.first.id : null;
    }
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  // ---- ICON & BACKGROUND STUDIOS ----

  Uint8List? _customIconBytes;
  Uint8List? _customBgBytes;

  Uint8List? get customIconBytes => _customIconBytes;
  Uint8List? get customBgBytes => _customBgBytes;

  Future<void> _loadLocalImageCaches() async {
    if (!kIsWeb) {
      _customIconBytes =
          await io_helper.readLocalImageBytes(_settings.customIconPhotoPath);
      _customBgBytes =
          await io_helper.readLocalImageBytes(_settings.backgroundLocalPath);
    }
  }

  Future<bool> applyBundledAppIcon(String iconId) async {
    _customIconBytes = null;
    await updateSettings((s) => s.copyWith(
          selectedIconId: iconId,
          customIconPhotoPath: '',
          customIconWebDataUrl: '',
          customIconUrl: '',
        ));
    return NativeBridge.setAppIcon(iconId);
  }

  Future<bool> pickCustomIconFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 88,
      );
      if (file == null) return false;
      final bytes = await file.readAsBytes();
      _customIconBytes = bytes;
      if (kIsWeb) {
        final dataUri = await NativeBridge.encodeBytesToDataUri(bytes);
        if (dataUri != null) {
          await updateSettings((s) => s.copyWith(
                customIconWebDataUrl: dataUri,
                customIconUrl: '',
              ));
          await NativeBridge.setWebCustomIconDataUri(dataUri);
          return true;
        }
      } else {
        final path = await io_helper.saveLocalImageBytes('custom_app_icon.png', bytes);
        await updateSettings((s) => s.copyWith(
              customIconPhotoPath: path,
              customIconUrl: '',
            ));
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> pinCustomShortcutToHomeScreen() async {
    final bytes = _customIconBytes ??
        await io_helper.readLocalImageBytes(_settings.customIconPhotoPath);
    return NativeBridge.pinCustomShortcut(
      label: _settings.customShortcutLabel,
      imagePath: _settings.customIconPhotoPath,
      imageBytes: bytes,
      imageUrl: _settings.customIconUrl,
      shape: _settings.customIconShape,
    );
  }

  Future<bool> pickBackgroundFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file == null) return false;
      final bytes = await file.readAsBytes();
      _customBgBytes = bytes;
      if (kIsWeb) {
        final dataUri = await NativeBridge.encodeBytesToDataUri(bytes, mime: 'image/jpeg');
        if (dataUri != null) {
          await updateSettings((s) => s.copyWith(
                backgroundType: BackgroundType.localGallery,
                backgroundWebDataUrl: dataUri,
              ));
          return true;
        }
      } else {
        final path = await io_helper.saveLocalImageBytes('custom_bg.jpg', bytes);
        await updateSettings((s) => s.copyWith(
              backgroundType: BackgroundType.localGallery,
              backgroundLocalPath: path,
            ));
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> setInternetBackgroundUrl(String url) async {
    await updateSettings((s) => s.copyWith(
          backgroundType: BackgroundType.internetUrl,
          backgroundUrl: url.trim(),
        ));
  }

  // ---- ANALYTICS & GAMIFICATION ----

  List<SessionRecord> get focusSessions =>
      _sessions.where((s) => s.phase == TimerPhase.focus).toList();

  int get todayFocusMinutes {
    final now = DateTime.now();
    return focusSessions
        .where((s) =>
            s.completedAt.year == now.year &&
            s.completedAt.month == now.month &&
            s.completedAt.day == now.day)
        .fold(0, (sum, s) => sum + (s.durationSeconds ~/ 60));
  }

  int get todayFocusSessionsCount {
    final now = DateTime.now();
    return focusSessions
        .where((s) =>
            s.completedAt.year == now.year &&
            s.completedAt.month == now.month &&
            s.completedAt.day == now.day)
        .length;
  }

  int get totalFocusMinutes =>
      focusSessions.fold(0, (sum, s) => sum + (s.durationSeconds ~/ 60));

  int get totalFocusSessionsCount => focusSessions.length;

  int get currentStreakDays {
    if (focusSessions.isEmpty) return 0;
    final days = focusSessions
        .map((s) => DateTime(s.completedAt.year, s.completedAt.month, s.completedAt.day))
        .toSet();
    var cursor = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }
    int streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreakDays {
    if (focusSessions.isEmpty) return 0;
    final days = focusSessions
        .map((s) => DateTime(s.completedAt.year, s.completedAt.month, s.completedAt.day))
        .toSet()
        .toList()
      ..sort();
    int best = 1;
    int run = 1;
    for (int i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  int get xpPoints => totalFocusMinutes * 4 + totalFocusSessionsCount * 25;
  int get focusLevel => max(1, (xpPoints ~/ 250) + 1);
  double get levelProgress => (xpPoints % 250) / 250.0;

  String levelRankName(bool isAr) {
    final lvl = focusLevel;
    if (lvl >= 25) return isAr ? 'أسطورة التركيز' : 'Focus Legend';
    if (lvl >= 15) return isAr ? 'سيد الإنتاجية' : 'Master Planner';
    if (lvl >= 8) return isAr ? 'مفكر عميق' : 'Deep Thinker';
    if (lvl >= 4) return isAr ? 'منجز منضبط' : 'Steady Achiever';
    return isAr ? 'منطلق نحو القمة' : 'Rising Starter';
  }

  List<MapEntry<DateTime, int>> last7DaysFocusMinutes() {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final res = <MapEntry<DateTime, int>>[];
    for (int i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final mins = focusSessions
          .where((s) =>
              s.completedAt.year == d.year &&
              s.completedAt.month == d.month &&
              s.completedAt.day == d.day)
          .fold(0, (sum, s) => sum + (s.durationSeconds ~/ 60));
      res.add(MapEntry(d, mins));
    }
    return res;
  }

  Map<DateTime, int> heatmapDays({int count = 70}) {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final map = <DateTime, int>{};
    for (int i = count - 1; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      map[d] = 0;
    }
    for (final s in focusSessions) {
      final d = DateTime(s.completedAt.year, s.completedAt.month, s.completedAt.day);
      if (map.containsKey(d)) {
        map[d] = (map[d] ?? 0) + (s.durationSeconds ~/ 60);
      }
    }
    return map;
  }

  Map<String, int> categoryMinutesBreakdown() {
    final map = <String, int>{};
    for (final s in focusSessions) {
      map[s.categoryId] = (map[s.categoryId] ?? 0) + (s.durationSeconds ~/ 60);
    }
    return map;
  }

  List<int> timeOfDayMinutes() {
    // [Morning 5-12, Afternoon 12-17, Evening 17-22, Night 22-5]
    final buckets = [0, 0, 0, 0];
    for (final s in focusSessions) {
      final h = s.completedAt.hour;
      final mins = s.durationSeconds ~/ 60;
      if (h >= 5 && h < 12) {
        buckets[0] += mins;
      } else if (h >= 12 && h < 17) {
        buckets[1] += mins;
      } else if (h >= 17 && h < 22) {
        buckets[2] += mins;
      } else {
        buckets[3] += mins;
      }
    }
    return buckets;
  }

  List<FocusBadge> computeBadges() {
    final totalHrs = totalFocusMinutes / 60.0;
    final bestStreak = bestStreakDays;
    final completedTasksCount = _tasks.where((t) => t.isCompleted).length;
    final hasNightSession = focusSessions.any((s) => s.completedAt.hour >= 22 || s.completedAt.hour < 5);
    final hasEarlySession = focusSessions.any((s) => s.completedAt.hour >= 5 && s.completedAt.hour < 9);

    return [
      FocusBadge(
        id: 'first_step',
        titleAr: 'الخطوة الأولى',
        titleEn: 'First Spark',
        descAr: 'أكمل أول جلسة تركيز لك',
        descEn: 'Complete your very first focus session',
        icon: Icons.bolt_rounded,
        color: const Color(0xFFFF485A),
        unlocked: totalFocusSessionsCount >= 1,
      ),
      FocusBadge(
        id: 'ten_sessions',
        titleAr: 'إيقاع ثابت',
        titleEn: 'Steady Rhythm',
        descAr: 'أكمل 10 جلسات تركيز',
        descEn: 'Complete 10 focus sessions',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFFB923C),
        unlocked: totalFocusSessionsCount >= 10,
      ),
      FocusBadge(
        id: 'ten_hours',
        titleAr: 'ماراثون 10 ساعات',
        titleEn: '10-Hour Marathon',
        descAr: 'اجمع 10 ساعات من التركيز الصافي',
        descEn: 'Accumulate 10 hours of pure focus',
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFFF6C95F),
        unlocked: totalHrs >= 10,
      ),
      FocusBadge(
        id: 'streak_7',
        titleAr: 'أسبوع من الالتزام',
        titleEn: '7-Day Streak',
        descAr: 'حافظ على سلسلة تركيز لـ 7 أيام متتالية',
        descEn: 'Maintain a 7-day consecutive streak',
        icon: Icons.whatshot_rounded,
        color: const Color(0xFF10F5B4),
        unlocked: bestStreak >= 7,
      ),
      FocusBadge(
        id: 'task_finisher',
        titleAr: 'منجز المهام',
        titleEn: 'Task Finisher',
        descAr: 'أكمل 5 مهام بنجاح',
        descEn: 'Finish 5 tasks completely',
        icon: Icons.task_alt_rounded,
        color: const Color(0xFF38BDF8),
        unlocked: completedTasksCount >= 5,
      ),
      FocusBadge(
        id: 'early_bird',
        titleAr: 'نجم الصباح',
        titleEn: 'Early Bird',
        descAr: 'أنجز جلسة قبل الساعة 9 صباحاً',
        descEn: 'Finish a session before 9 AM',
        icon: Icons.wb_sunny_rounded,
        color: const Color(0xFFFBBF24),
        unlocked: hasEarlySession,
      ),
      FocusBadge(
        id: 'night_owl',
        titleAr: 'حارس الليل',
        titleEn: 'Night Owl',
        descAr: 'أنجز جلسة تركيز ليلية متأخرة',
        descEn: 'Finish a late-night focus session',
        icon: Icons.nights_stay_rounded,
        color: const Color(0xFFA78BFA),
        unlocked: hasNightSession,
      ),
      FocusBadge(
        id: 'master_50',
        titleAr: 'سيد التركيز',
        titleEn: 'Focus Master',
        descAr: 'أكمل 50 جلسة تركيز',
        descEn: 'Complete 50 focus sessions',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFF22D3EE),
        unlocked: totalFocusSessionsCount >= 50,
      ),
    ];
  }

  Future<void> loadDemoAnalyticsData() async {
    final rng = Random(77);
    final now = DateTime.now();
    final cats = ['study', 'work', 'reading', 'coding', 'review'];
    final titles = [
      'مراجعة شاملة وملاحظات',
      'قراءة متعمقة',
      'تطبيق عملي وحل تمارين',
      'تنظيم الملخص النهائي',
    ];
    for (int d = 0; d < 28; d++) {
      if (d > 2 && rng.nextDouble() < 0.25) continue;
      final count = d == 0 ? 3 : 1 + rng.nextInt(4);
      for (int j = 0; j < count; j++) {
        final day = now.subtract(Duration(days: d));
        final hour = [8, 10, 14, 17, 20, 22][rng.nextInt(6)];
        final dt = DateTime(day.year, day.month, day.day, hour, rng.nextInt(50));
        _sessions.add(SessionRecord(
          id: 'demo_${d}_$j',
          phase: TimerPhase.focus,
          durationSeconds: [25, 25, 50, 45][rng.nextInt(4)] * 60,
          completedAt: dt,
          categoryId: cats[rng.nextInt(cats.length)],
          taskTitle: titles[rng.nextInt(titles.length)],
          mood: ['deep', 'good'][rng.nextInt(2)],
        ));
      }
    }
    _sessions.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  Future<void> clearSessionsOnly() async {
    _sessions.clear();
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  String exportBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'برومودورو — حسين علي',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(),
      'tasks': _tasks.map((e) => e.toJson()).toList(),
      'sessions': _sessions.map((e) => e.toJson()).toList(),
    });
  }

  String exportSessionsCsv() {
    final buf = StringBuffer('id,phase,minutes,completedAt,category,task,mood,note\n');
    for (final s in _sessions) {
      final mins = (s.durationSeconds / 60).round();
      final task = (s.taskTitle ?? '').replaceAll(',', ' ');
      final note = s.note.replaceAll(',', ' ');
      buf.writeln('${s.id},${s.phase.name},$mins,${s.completedAt.toIso8601String()},${s.categoryId},$task,${s.mood},$note');
    }
    return buf.toString();
  }

  Future<bool> importBackupJson(String raw) async {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map['settings'] != null) {
        _settings = AppSettings.fromJson(map['settings'] as Map<String, dynamic>);
        await _storage.saveSettings(_settings);
      }
      if (map['tasks'] != null) {
        _tasks = (map['tasks'] as List<dynamic>)
            .map((e) => PomodoroTask.fromJson(e as Map<String, dynamic>))
            .toList();
        await _storage.saveTasks(_tasks);
      }
      if (map['sessions'] != null) {
        _sessions = (map['sessions'] as List<dynamic>)
            .map((e) => SessionRecord.fromJson(e as Map<String, dynamic>))
            .toList();
        await _storage.saveSessions(_sessions);
      }
      _resetPhaseDurationOnly(TimerPhase.focus);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
