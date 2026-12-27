import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../models/app_models.dart';

class AudioEngine {
  final Map<String, AudioPlayer> _ambientPlayers = {};
  final Set<String> _playingIds = {};
  AudioPlayer? _alarmPlayer;
  AudioPlayer? _tickPlayer;
  AudioPlayer? _customPlayer;
  StreamSubscription<void>? _customCompleteSub;
  StreamSubscription<Duration>? _customPosSub;
  StreamSubscription<Duration>? _customDurSub;

  bool _muted = false;
  bool _isCustomPlaying = false;
  String? _loadedCustomSource;
  Duration _customPosition = Duration.zero;
  Duration _customDuration = Duration.zero;

  VoidCallback? onCustomStateChanged;
  VoidCallback? onCustomTrackEnded;

  bool get isMuted => _muted;
  bool get isCustomPlaying => _isCustomPlaying;
  Duration get customPosition => _customPosition;
  Duration get customDuration => _customDuration;

  void setMuted(bool muted, Map<String, double> volumes, {bool shouldPlay = true}) {
    _muted = muted;
    syncMix(volumes, shouldPlay: shouldPlay);
    if (_muted && _isCustomPlaying) {
      pauseCustomTrack();
    }
  }

  Future<void> syncMix(Map<String, double> volumes, {bool shouldPlay = true}) async {
    for (final track in SoundTrackItem.all) {
      final rawVol = volumes[track.id] ?? 0.0;
      final active = !_muted && shouldPlay && rawVol > 0.02;

      if (active) {
        try {
          final player = _ambientPlayers.putIfAbsent(track.id, () => AudioPlayer());
          await player.setVolume(rawVol.clamp(0.0, 1.0));
          if (!_playingIds.contains(track.id)) {
            await player.setReleaseMode(ReleaseMode.loop);
            await player.play(AssetSource(track.assetPath));
            _playingIds.add(track.id);
          }
        } catch (_) {}
      } else {
        if (_playingIds.contains(track.id)) {
          final player = _ambientPlayers[track.id];
          _playingIds.remove(track.id);
          try {
            await player?.pause();
          } catch (_) {}
        }
      }
    }
  }

  Future<void> stopAllAmbient() async {
    for (final entry in _ambientPlayers.entries) {
      try {
        await entry.value.pause();
      } catch (_) {}
    }
    _playingIds.clear();
  }

  void _ensureCustomPlayer() {
    if (_customPlayer != null) return;
    _customPlayer = AudioPlayer();
    _customPosSub = _customPlayer!.onPositionChanged.listen((pos) {
      _customPosition = pos;
      onCustomStateChanged?.call();
    });
    _customDurSub = _customPlayer!.onDurationChanged.listen((dur) {
      _customDuration = dur;
      onCustomStateChanged?.call();
    });
    _customCompleteSub = _customPlayer!.onPlayerComplete.listen((_) {
      _isCustomPlaying = false;
      _customPosition = Duration.zero;
      onCustomStateChanged?.call();
      onCustomTrackEnded?.call();
    });
  }

  Future<void> playCustomTrack(
    CustomAudioTrack track, {
    required double volume,
    bool loopSingle = true,
  }) async {
    if (track.sourcePath.isEmpty) return;
    try {
      _ensureCustomPlayer();
      await _customPlayer!.setVolume(_muted ? 0.0 : volume.clamp(0.0, 1.0));
      await _customPlayer!.setReleaseMode(
        loopSingle ? ReleaseMode.loop : ReleaseMode.release,
      );

      final isRemoteOrData = track.isUrl ||
          track.sourcePath.startsWith('http://') ||
          track.sourcePath.startsWith('https://') ||
          track.sourcePath.startsWith('data:') ||
          track.sourcePath.startsWith('blob:');

      if (_loadedCustomSource != track.sourcePath || !_isCustomPlaying) {
        _loadedCustomSource = track.sourcePath;
        if (kIsWeb || isRemoteOrData) {
          await _customPlayer!.play(UrlSource(track.sourcePath));
        } else {
          await _customPlayer!.play(DeviceFileSource(track.sourcePath));
        }
      } else {
        await _customPlayer!.resume();
      }
      _isCustomPlaying = true;
      onCustomStateChanged?.call();
    } catch (_) {
      _isCustomPlaying = false;
      onCustomStateChanged?.call();
    }
  }

  Future<void> pauseCustomTrack() async {
    if (!_isCustomPlaying || _customPlayer == null) return;
    try {
      await _customPlayer!.pause();
      _isCustomPlaying = false;
      onCustomStateChanged?.call();
    } catch (_) {}
  }

  Future<void> stopCustomTrack() async {
    if (_customPlayer == null) return;
    try {
      await _customPlayer!.stop();
      _isCustomPlaying = false;
      _loadedCustomSource = null;
      _customPosition = Duration.zero;
      onCustomStateChanged?.call();
    } catch (_) {}
  }

  Future<void> setCustomVolume(double volume) async {
    if (_customPlayer == null) return;
    try {
      await _customPlayer!.setVolume(_muted ? 0.0 : volume.clamp(0.0, 1.0));
    } catch (_) {}
  }

  Future<void> setCustomLoop(bool loopSingle) async {
    if (_customPlayer == null) return;
    try {
      await _customPlayer!.setReleaseMode(
        loopSingle ? ReleaseMode.loop : ReleaseMode.release,
      );
    } catch (_) {}
  }

  Future<void> seekCustom(Duration position) async {
    if (_customPlayer == null) return;
    try {
      await _customPlayer!.seek(position);
    } catch (_) {}
  }

  Future<void> playAlarm(
    String alarmId,
    double volume, {
    String customAlarmPath = '',
  }) async {
    try {
      _alarmPlayer ??= AudioPlayer();
      await _alarmPlayer!.stop();
      await _alarmPlayer!.setReleaseMode(ReleaseMode.release);
      await _alarmPlayer!.setVolume(volume.clamp(0.0, 1.0));

      if (customAlarmPath.isNotEmpty) {
        final isRemoteOrData = customAlarmPath.startsWith('http://') ||
            customAlarmPath.startsWith('https://') ||
            customAlarmPath.startsWith('data:') ||
            customAlarmPath.startsWith('blob:');
        if (kIsWeb || isRemoteOrData) {
          await _alarmPlayer!.play(UrlSource(customAlarmPath));
        } else {
          await _alarmPlayer!.play(DeviceFileSource(customAlarmPath));
        }
        return;
      }

      final item = AlarmSoundItem.all.firstWhere(
        (e) => e.id == alarmId,
        orElse: () => AlarmSoundItem.all.first,
      );
      await _alarmPlayer!.play(AssetSource(item.assetPath));
    } catch (_) {}
  }

  Future<void> playTick({double volume = 0.25}) async {
    try {
      _tickPlayer ??= AudioPlayer();
      await _tickPlayer!.setVolume(volume);
      await _tickPlayer!.play(AssetSource('audio/tick.wav'));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _customCompleteSub?.cancel();
    await _customPosSub?.cancel();
    await _customDurSub?.cancel();
    for (final p in _ambientPlayers.values) {
      try {
        await p.dispose();
      } catch (_) {}
    }
    try {
      await _customPlayer?.dispose();
    } catch (_) {}
    try {
      await _alarmPlayer?.dispose();
    } catch (_) {}
    try {
      await _tickPlayer?.dispose();
    } catch (_) {}
  }
}
