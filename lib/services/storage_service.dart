import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';

class StorageService {
  static const _kSettings = 'promodoro_hussein_settings_v1';
  static const _kTasks = 'promodoro_hussein_tasks_v1';
  static const _kSessions = 'promodoro_hussein_sessions_v1';
  static const _kInitialized = 'promodoro_hussein_initialized_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> isInitialized() async {
    final p = await _prefs;
    return p.getBool(_kInitialized) ?? false;
  }

  Future<void> markInitialized() async {
    final p = await _prefs;
    await p.setBool(_kInitialized, true);
  }

  Future<AppSettings> loadSettings() async {
    final p = await _prefs;
    final raw = p.getString(_kSettings);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      return AppSettings.decode(raw);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final p = await _prefs;
    await p.setString(_kSettings, settings.encode());
  }

  Future<List<PomodoroTask>> loadTasks() async {
    final p = await _prefs;
    final raw = p.getString(_kTasks);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PomodoroTask.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<PomodoroTask> tasks) async {
    final p = await _prefs;
    await p.setString(_kTasks, jsonEncode(tasks.map((e) => e.toJson()).toList()));
  }

  Future<List<SessionRecord>> loadSessions() async {
    final p = await _prefs;
    final raw = p.getString(_kSessions);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SessionRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSessions(List<SessionRecord> sessions) async {
    final p = await _prefs;
    await p.setString(
      _kSessions,
      jsonEncode(sessions.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearAll() async {
    final p = await _prefs;
    await p.remove(_kSettings);
    await p.remove(_kTasks);
    await p.remove(_kSessions);
  }
}
