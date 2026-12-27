import 'dart:convert';
import 'package:flutter/material.dart';

enum TimerPhase { focus, shortBreak, longBreak }

enum TimerFaceStyle { neonRing, flipClock, ultraMinimal, breathingOrb }

enum BackgroundType {
  proWallpaper,
  liveShader,
  internetUrl,
  localGallery,
  solidGradient,
}

enum LiveShaderStyle { aurora, starfield, particles, waves, embers }

enum TaskPriority { high, medium, normal }

class TimerPreset {
  final String id;
  final String nameAr;
  final String nameEn;
  final String descAr;
  final String descEn;
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int rounds;
  final bool isFlowtime;

  const TimerPreset({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descAr,
    required this.descEn,
    required this.focusMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    this.rounds = 4,
    this.isFlowtime = false,
  });

  static const List<TimerPreset> defaults = [
    TimerPreset(
      id: 'classic',
      nameAr: 'كلاسيك 25/5',
      nameEn: 'Classic 25/5',
      descAr: 'النظام الذهبي المتوازن للتركيز اليومي',
      descEn: 'Balanced classic focus rhythm',
      focusMinutes: 25,
      shortBreakMinutes: 5,
      longBreakMinutes: 15,
      rounds: 4,
    ),
    TimerPreset(
      id: 'deep_work',
      nameAr: 'عمل عميق 50/10',
      nameEn: 'Deep Work 50/10',
      descAr: 'جلسات مركزة للمهام الثقيلة والتحليل',
      descEn: 'Extended blocks for deep immersion',
      focusMinutes: 50,
      shortBreakMinutes: 10,
      longBreakMinutes: 25,
      rounds: 3,
    ),
    TimerPreset(
      id: 'balanced_52',
      nameAr: 'إيقاع 52/17',
      nameEn: '52/17 Rule',
      descAr: 'مبني على أبحاث أعلى إنتاجية بشرية',
      descEn: 'Research-backed peak productivity cadence',
      focusMinutes: 52,
      shortBreakMinutes: 17,
      longBreakMinutes: 30,
      rounds: 3,
    ),
    TimerPreset(
      id: 'marathon',
      nameAr: 'ماراثون 90/20',
      nameEn: 'Marathon 90/20',
      descAr: 'دورة ألتراديان كاملة للإنجاز الأقصى',
      descEn: 'Full ultradian cycle for intense study',
      focusMinutes: 90,
      shortBreakMinutes: 20,
      longBreakMinutes: 35,
      rounds: 2,
    ),
    TimerPreset(
      id: 'sprint',
      nameAr: 'سبرنت 15/3',
      nameEn: 'Sprint 15/3',
      descAr: 'بداية سريعة للتغلب على التسويف',
      descEn: 'Quick warm-up to beat procrastination',
      focusMinutes: 15,
      shortBreakMinutes: 3,
      longBreakMinutes: 10,
      rounds: 4,
    ),
    TimerPreset(
      id: 'flowtime',
      nameAr: 'تدفق حر ∞',
      nameEn: 'Flowtime ∞',
      descAr: 'عدّ تصاعدي مفتوح يحسب استراحتك تلقائياً',
      descEn: 'Count-up timer that earns proportional breaks',
      focusMinutes: 0,
      shortBreakMinutes: 5,
      longBreakMinutes: 15,
      rounds: 4,
      isFlowtime: true,
    ),
  ];
}

class AppIconVariant {
  final String id;
  final String nameAr;
  final String nameEn;
  final String assetPath;
  final Color previewAccent;

  const AppIconVariant({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.assetPath,
    required this.previewAccent,
  });

  static const List<AppIconVariant> all = [
    AppIconVariant(
      id: 'classic_crimson',
      nameAr: 'القرمزي الكلاسيكي',
      nameEn: 'Classic Crimson',
      assetPath: 'assets/icons/classic_crimson.png',
      previewAccent: Color(0xFFFF485A),
    ),
    AppIconVariant(
      id: 'obsidian_gold',
      nameAr: 'أوبسيديان ذهبي',
      nameEn: 'Obsidian Gold',
      assetPath: 'assets/icons/obsidian_gold.png',
      previewAccent: Color(0xFFF6C95F),
    ),
    AppIconVariant(
      id: 'neon_emerald',
      nameAr: 'زمرد نيون',
      nameEn: 'Neon Emerald',
      assetPath: 'assets/icons/neon_emerald.png',
      previewAccent: Color(0xFF10F5B4),
    ),
    AppIconVariant(
      id: 'royal_amethyst',
      nameAr: 'جمشت ملكي',
      nameEn: 'Royal Amethyst',
      assetPath: 'assets/icons/royal_amethyst.png',
      previewAccent: Color(0xFFB370FF),
    ),
    AppIconVariant(
      id: 'arctic_minimal',
      nameAr: 'أبيض مينيمال',
      nameEn: 'Arctic Minimal',
      assetPath: 'assets/icons/arctic_minimal.png',
      previewAccent: Color(0xFFEF4444),
    ),
    AppIconVariant(
      id: 'cyber_sunset',
      nameAr: 'غروب سايبر',
      nameEn: 'Cyber Sunset',
      assetPath: 'assets/icons/cyber_sunset.png',
      previewAccent: Color(0xFFFF9F43),
    ),
    AppIconVariant(
      id: 'stealth_carbon',
      nameAr: 'كاربون داكن',
      nameEn: 'Stealth Carbon',
      assetPath: 'assets/icons/stealth_carbon.png',
      previewAccent: Color(0xFF60A5FA),
    ),
    AppIconVariant(
      id: 'oceanic_depth',
      nameAr: 'أعماق المحيط',
      nameEn: 'Oceanic Depth',
      assetPath: 'assets/icons/oceanic_depth.png',
      previewAccent: Color(0xFF22D3EE),
    ),
  ];
}

class ProWallpaper {
  final String id;
  final String nameAr;
  final String nameEn;
  final String assetPath;
  final Color suggestedAccent;

  const ProWallpaper({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.assetPath,
    required this.suggestedAccent,
  });

  static const List<ProWallpaper> all = [
    ProWallpaper(
      id: 'obsidian_aurora',
      nameAr: 'شفق قطبي',
      nameEn: 'Obsidian Aurora',
      assetPath: 'assets/wallpapers/wall_obsidian_aurora.jpg',
      suggestedAccent: Color(0xFF22D3EE),
    ),
    ProWallpaper(
      id: 'crimson_silk',
      nameAr: 'حرير قرمزي',
      nameEn: 'Crimson Silk',
      assetPath: 'assets/wallpapers/wall_crimson_silk.jpg',
      suggestedAccent: Color(0xFFFF485A),
    ),
    ProWallpaper(
      id: 'emerald_mist',
      nameAr: 'ضباب زمردي',
      nameEn: 'Emerald Mist',
      assetPath: 'assets/wallpapers/wall_emerald_mist.jpg',
      suggestedAccent: Color(0xFF10F5B4),
    ),
    ProWallpaper(
      id: 'golden_eclipse',
      nameAr: 'كسوف ذهبي',
      nameEn: 'Golden Eclipse',
      assetPath: 'assets/wallpapers/wall_golden_eclipse.jpg',
      suggestedAccent: Color(0xFFF6C95F),
    ),
    ProWallpaper(
      id: 'royal_nebula',
      nameAr: 'سديم ملكي',
      nameEn: 'Royal Nebula',
      assetPath: 'assets/wallpapers/wall_royal_nebula.jpg',
      suggestedAccent: Color(0xFFB370FF),
    ),
    ProWallpaper(
      id: 'ocean_abyss',
      nameAr: 'عمق المحيط',
      nameEn: 'Ocean Abyss',
      assetPath: 'assets/wallpapers/wall_ocean_abyss.jpg',
      suggestedAccent: Color(0xFF38BDF8),
    ),
  ];
}

class SoundTrackItem {
  final String id;
  final String nameAr;
  final String nameEn;
  final String assetPath;
  final IconData icon;
  final Color color;

  const SoundTrackItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.assetPath,
    required this.icon,
    required this.color,
  });

  static const List<SoundTrackItem> all = [
    SoundTrackItem(
      id: 'rain',
      nameAr: 'مطر هادئ',
      nameEn: 'Gentle Rain',
      assetPath: 'audio/rain.wav',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF38BDF8),
    ),
    SoundTrackItem(
      id: 'storm',
      nameAr: 'عاصفة ورعد',
      nameEn: 'Thunderstorm',
      assetPath: 'audio/storm.wav',
      icon: Icons.thunderstorm_rounded,
      color: Color(0xFF818CF8),
    ),
    SoundTrackItem(
      id: 'ocean',
      nameAr: 'أمواج البحر',
      nameEn: 'Ocean Waves',
      assetPath: 'audio/ocean.wav',
      icon: Icons.waves_rounded,
      color: Color(0xFF22D3EE),
    ),
    SoundTrackItem(
      id: 'fireplace',
      nameAr: 'نار المدفأة',
      nameEn: 'Fireplace',
      assetPath: 'audio/fireplace.wav',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFB923C),
    ),
    SoundTrackItem(
      id: 'cafe',
      nameAr: 'أجواء مقهى',
      nameEn: 'Cozy Café',
      assetPath: 'audio/cafe.wav',
      icon: Icons.local_cafe_rounded,
      color: Color(0xFFFBBF24),
    ),
    SoundTrackItem(
      id: 'brown_noise',
      nameAr: 'ضوضاء بنية',
      nameEn: 'Brown Noise',
      assetPath: 'audio/brown_noise.wav',
      icon: Icons.graphic_eq_rounded,
      color: Color(0xFFA78BFA),
    ),
    SoundTrackItem(
      id: 'white_noise',
      nameAr: 'ضوضاء بيضاء',
      nameEn: 'White Noise',
      assetPath: 'audio/white_noise.wav',
      icon: Icons.air_rounded,
      color: Color(0xFF94A3B8),
    ),
    SoundTrackItem(
      id: 'alpha_focus',
      nameAr: 'تردد ألفا للتركيز',
      nameEn: 'Alpha Waves',
      assetPath: 'audio/alpha_focus.wav',
      icon: Icons.blur_on_rounded,
      color: Color(0xFF34D399),
    ),
  ];
}

class AlarmSoundItem {
  final String id;
  final String nameAr;
  final String nameEn;
  final String assetPath;

  const AlarmSoundItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.assetPath,
  });

  static const List<AlarmSoundItem> all = [
    AlarmSoundItem(
      id: 'chime_zen',
      nameAr: 'جرس زن نقي',
      nameEn: 'Zen Bell',
      assetPath: 'audio/chime_zen.wav',
    ),
    AlarmSoundItem(
      id: 'chime_tibetan',
      nameAr: 'وعاء تبتي عميق',
      nameEn: 'Tibetan Bowl',
      assetPath: 'audio/chime_tibetan.wav',
    ),
    AlarmSoundItem(
      id: 'chime_crystal',
      nameAr: 'أوتار كريستال',
      nameEn: 'Crystal Chime',
      assetPath: 'audio/chime_crystal.wav',
    ),
    AlarmSoundItem(
      id: 'chime_digital',
      nameAr: 'نبضة رقمية حديثة',
      nameEn: 'Modern Pulse',
      assetPath: 'audio/chime_digital.wav',
    ),
    AlarmSoundItem(
      id: 'chime_gentle',
      nameAr: 'تنبيه ناعم دافئ',
      nameEn: 'Gentle Swell',
      assetPath: 'audio/chime_gentle.wav',
    ),
  ];
}

class TaskCategory {
  final String id;
  final String nameAr;
  final String nameEn;
  final Color color;
  final IconData icon;

  const TaskCategory({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.color,
    required this.icon,
  });

  static const List<TaskCategory> all = [
    TaskCategory(
      id: 'study',
      nameAr: 'دراسة',
      nameEn: 'Study',
      color: Color(0xFF38BDF8),
      icon: Icons.menu_book_rounded,
    ),
    TaskCategory(
      id: 'work',
      nameAr: 'عمل',
      nameEn: 'Work',
      color: Color(0xFFFF485A),
      icon: Icons.work_outline_rounded,
    ),
    TaskCategory(
      id: 'reading',
      nameAr: 'قراءة',
      nameEn: 'Reading',
      color: Color(0xFF34D399),
      icon: Icons.auto_stories_rounded,
    ),
    TaskCategory(
      id: 'coding',
      nameAr: 'تطوير',
      nameEn: 'Projects',
      color: Color(0xFFA78BFA),
      icon: Icons.code_rounded,
    ),
    TaskCategory(
      id: 'review',
      nameAr: 'مراجعة',
      nameEn: 'Review',
      color: Color(0xFFFBBF24),
      icon: Icons.fact_check_rounded,
    ),
    TaskCategory(
      id: 'personal',
      nameAr: 'شخصي',
      nameEn: 'Personal',
      color: Color(0xFFF472B6),
      icon: Icons.person_outline_rounded,
    ),
  ];

  static TaskCategory byId(String id) {
    return all.firstWhere((e) => e.id == id, orElse: () => all.first);
  }
}

class SubTask {
  final String id;
  final String title;
  final bool done;

  const SubTask({required this.id, required this.title, this.done = false});

  SubTask copyWith({String? title, bool? done}) => SubTask(
        id: id,
        title: title ?? this.title,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
        id: json['id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
      );
}

class PomodoroTask {
  final String id;
  final String title;
  final String notes;
  final String categoryId;
  final TaskPriority priority;
  final int estimatedPomodoros;
  final int completedPomodoros;
  final bool isCompleted;
  final List<SubTask> subTasks;
  final DateTime createdAt;

  const PomodoroTask({
    required this.id,
    required this.title,
    this.notes = '',
    this.categoryId = 'study',
    this.priority = TaskPriority.medium,
    this.estimatedPomodoros = 4,
    this.completedPomodoros = 0,
    this.isCompleted = false,
    this.subTasks = const [],
    required this.createdAt,
  });

  PomodoroTask copyWith({
    String? title,
    String? notes,
    String? categoryId,
    TaskPriority? priority,
    int? estimatedPomodoros,
    int? completedPomodoros,
    bool? isCompleted,
    List<SubTask>? subTasks,
  }) {
    return PomodoroTask(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      isCompleted: isCompleted ?? this.isCompleted,
      subTasks: subTasks ?? this.subTasks,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'categoryId': categoryId,
        'priority': priority.name,
        'estimatedPomodoros': estimatedPomodoros,
        'completedPomodoros': completedPomodoros,
        'isCompleted': isCompleted,
        'subTasks': subTasks.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory PomodoroTask.fromJson(Map<String, dynamic> json) => PomodoroTask(
        id: json['id'] as String,
        title: json['title'] as String,
        notes: json['notes'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? 'study',
        priority: TaskPriority.values.firstWhere(
          (e) => e.name == json['priority'],
          orElse: () => TaskPriority.medium,
        ),
        estimatedPomodoros: json['estimatedPomodoros'] as int? ?? 4,
        completedPomodoros: json['completedPomodoros'] as int? ?? 0,
        isCompleted: json['isCompleted'] as bool? ?? false,
        subTasks: (json['subTasks'] as List<dynamic>? ?? [])
            .map((e) => SubTask.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class SessionRecord {
  final String id;
  final TimerPhase phase;
  final int durationSeconds;
  final DateTime completedAt;
  final String? taskId;
  final String? taskTitle;
  final String categoryId;
  final String mood; // 'deep', 'good', 'tired', ''
  final String note;

  const SessionRecord({
    required this.id,
    required this.phase,
    required this.durationSeconds,
    required this.completedAt,
    this.taskId,
    this.taskTitle,
    this.categoryId = 'study',
    this.mood = '',
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'phase': phase.name,
        'durationSeconds': durationSeconds,
        'completedAt': completedAt.toIso8601String(),
        'taskId': taskId,
        'taskTitle': taskTitle,
        'categoryId': categoryId,
        'mood': mood,
        'note': note,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> json) => SessionRecord(
        id: json['id'] as String,
        phase: TimerPhase.values.firstWhere(
          (e) => e.name == json['phase'],
          orElse: () => TimerPhase.focus,
        ),
        durationSeconds: json['durationSeconds'] as int? ?? 1500,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
        taskId: json['taskId'] as String?,
        taskTitle: json['taskTitle'] as String?,
        categoryId: json['categoryId'] as String? ?? 'study',
        mood: json['mood'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}

class SoundMixPreset {
  final String id;
  final String name;
  final Map<String, double> volumes;

  const SoundMixPreset({
    required this.id,
    required this.name,
    required this.volumes,
  });

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'volumes': volumes};

  factory SoundMixPreset.fromJson(Map<String, dynamic> json) => SoundMixPreset(
        id: json['id'] as String,
        name: json['name'] as String,
        volumes: (json['volumes'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      );
}

class AppSettings {
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;
  final int dailyGoalSessions;
  final String activePresetId;
  final bool isFlowtimeMode;
  final bool autoStartBreak;
  final bool autoStartFocus;
  final bool keepScreenAwake;
  final bool strictFocusMode;
  final bool playAmbientOnlyInFocus;
  final bool tickSoundEnabled;
  final bool halfwayChimeEnabled;
  final String alarmSoundId;
  final double alarmVolume;
  final bool vibrateEnabled;
  final bool notificationsEnabled;
  final bool breakBreathingEnabled;
  final String languageCode; // 'ar' or 'en'
  final int accentColorValue;
  final bool darkMode;
  final bool amoledBlack;
  final TimerFaceStyle timerFace;
  final BackgroundType backgroundType;
  final String backgroundWallpaperId;
  final LiveShaderStyle backgroundShaderId;
  final String backgroundUrl;
  final String backgroundLocalPath;
  final String backgroundWebDataUrl;
  final int backgroundGradientIndex;
  final double backgroundBlur;
  final double backgroundDim;
  final double glassOpacity;
  final String selectedIconId;
  final String customIconPhotoPath;
  final String customIconWebDataUrl;
  final String customIconUrl;
  final String customIconShape; // 'squircle' | 'circle' | 'square'
  final String customShortcutLabel;
  final String ownerName;
  final Map<String, double> activeSoundVolumes;
  final List<SoundMixPreset> savedSoundPresets;

  const AppSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.sessionsBeforeLongBreak = 4,
    this.dailyGoalSessions = 8,
    this.activePresetId = 'classic',
    this.isFlowtimeMode = false,
    this.autoStartBreak = false,
    this.autoStartFocus = false,
    this.keepScreenAwake = true,
    this.strictFocusMode = false,
    this.playAmbientOnlyInFocus = false,
    this.tickSoundEnabled = false,
    this.halfwayChimeEnabled = false,
    this.alarmSoundId = 'chime_zen',
    this.alarmVolume = 0.85,
    this.vibrateEnabled = true,
    this.notificationsEnabled = true,
    this.breakBreathingEnabled = true,
    this.languageCode = 'ar',
    this.accentColorValue = 0xFFFF485A,
    this.darkMode = true,
    this.amoledBlack = false,
    this.timerFace = TimerFaceStyle.neonRing,
    this.backgroundType = BackgroundType.proWallpaper,
    this.backgroundWallpaperId = 'obsidian_aurora',
    this.backgroundShaderId = LiveShaderStyle.aurora,
    this.backgroundUrl = '',
    this.backgroundLocalPath = '',
    this.backgroundWebDataUrl = '',
    this.backgroundGradientIndex = 0,
    this.backgroundBlur = 0.0,
    this.backgroundDim = 0.42,
    this.glassOpacity = 0.14,
    this.selectedIconId = 'classic_crimson',
    this.customIconPhotoPath = '',
    this.customIconWebDataUrl = '',
    this.customIconUrl = '',
    this.customIconShape = 'squircle',
    this.customShortcutLabel = 'برومودورو',
    this.ownerName = 'حسين علي',
    this.activeSoundVolumes = const {},
    this.savedSoundPresets = const [
      SoundMixPreset(
        id: 'preset_rain_fire',
        name: 'مطر ومدفأة',
        volumes: {'rain': 0.65, 'fireplace': 0.45},
      ),
      SoundMixPreset(
        id: 'preset_deep_cafe',
        name: 'مقهى وتركيز',
        volumes: {'cafe': 0.55, 'brown_noise': 0.35},
      ),
      SoundMixPreset(
        id: 'preset_alpha_ocean',
        name: 'أمواج وألفا',
        volumes: {'ocean': 0.5, 'alpha_focus': 0.4},
      ),
    ],
    this.customAudioTracks = const [],
    this.activeCustomTrackId,
    this.customMusicVolume = 0.78,
    this.loopCustomMusic = true,
    this.playCustomMusicOnlyInFocus = false,
    this.customAlarmPath = '',
    this.appLockEnabled = false,
    this.appLockHardMode = false,
    this.lockedAppPackages = const [],
  });

  final List<CustomAudioTrack> customAudioTracks;
  final String? activeCustomTrackId;
  final double customMusicVolume;
  final bool loopCustomMusic;
  final bool playCustomMusicOnlyInFocus;
  final String customAlarmPath;
  final bool appLockEnabled;
  final bool appLockHardMode;
  final List<String> lockedAppPackages;

  AppSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLongBreak,
    int? dailyGoalSessions,
    String? activePresetId,
    bool? isFlowtimeMode,
    bool? autoStartBreak,
    bool? autoStartFocus,
    bool? keepScreenAwake,
    bool? strictFocusMode,
    bool? playAmbientOnlyInFocus,
    bool? tickSoundEnabled,
    bool? halfwayChimeEnabled,
    String? alarmSoundId,
    double? alarmVolume,
    bool? vibrateEnabled,
    bool? notificationsEnabled,
    bool? breakBreathingEnabled,
    String? languageCode,
    int? accentColorValue,
    bool? darkMode,
    bool? amoledBlack,
    TimerFaceStyle? timerFace,
    BackgroundType? backgroundType,
    String? backgroundWallpaperId,
    LiveShaderStyle? backgroundShaderId,
    String? backgroundUrl,
    String? backgroundLocalPath,
    String? backgroundWebDataUrl,
    int? backgroundGradientIndex,
    double? backgroundBlur,
    double? backgroundDim,
    double? glassOpacity,
    String? selectedIconId,
    String? customIconPhotoPath,
    String? customIconWebDataUrl,
    String? customIconUrl,
    String? customIconShape,
    String? customShortcutLabel,
    String? ownerName,
    Map<String, double>? activeSoundVolumes,
    List<SoundMixPreset>? savedSoundPresets,
    List<CustomAudioTrack>? customAudioTracks,
    String? activeCustomTrackId,
    bool clearActiveCustomTrackId = false,
    double? customMusicVolume,
    bool? loopCustomMusic,
    bool? playCustomMusicOnlyInFocus,
    String? customAlarmPath,
    bool? appLockEnabled,
    bool? appLockHardMode,
    List<String>? lockedAppPackages,
  }) {
    return AppSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      sessionsBeforeLongBreak: sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
      dailyGoalSessions: dailyGoalSessions ?? this.dailyGoalSessions,
      activePresetId: activePresetId ?? this.activePresetId,
      isFlowtimeMode: isFlowtimeMode ?? this.isFlowtimeMode,
      autoStartBreak: autoStartBreak ?? this.autoStartBreak,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      strictFocusMode: strictFocusMode ?? this.strictFocusMode,
      playAmbientOnlyInFocus: playAmbientOnlyInFocus ?? this.playAmbientOnlyInFocus,
      tickSoundEnabled: tickSoundEnabled ?? this.tickSoundEnabled,
      halfwayChimeEnabled: halfwayChimeEnabled ?? this.halfwayChimeEnabled,
      alarmSoundId: alarmSoundId ?? this.alarmSoundId,
      alarmVolume: alarmVolume ?? this.alarmVolume,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      breakBreathingEnabled: breakBreathingEnabled ?? this.breakBreathingEnabled,
      languageCode: languageCode ?? this.languageCode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      darkMode: darkMode ?? this.darkMode,
      amoledBlack: amoledBlack ?? this.amoledBlack,
      timerFace: timerFace ?? this.timerFace,
      backgroundType: backgroundType ?? this.backgroundType,
      backgroundWallpaperId: backgroundWallpaperId ?? this.backgroundWallpaperId,
      backgroundShaderId: backgroundShaderId ?? this.backgroundShaderId,
      backgroundUrl: backgroundUrl ?? this.backgroundUrl,
      backgroundLocalPath: backgroundLocalPath ?? this.backgroundLocalPath,
      backgroundWebDataUrl: backgroundWebDataUrl ?? this.backgroundWebDataUrl,
      backgroundGradientIndex: backgroundGradientIndex ?? this.backgroundGradientIndex,
      backgroundBlur: backgroundBlur ?? this.backgroundBlur,
      backgroundDim: backgroundDim ?? this.backgroundDim,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      selectedIconId: selectedIconId ?? this.selectedIconId,
      customIconPhotoPath: customIconPhotoPath ?? this.customIconPhotoPath,
      customIconWebDataUrl: customIconWebDataUrl ?? this.customIconWebDataUrl,
      customIconUrl: customIconUrl ?? this.customIconUrl,
      customIconShape: customIconShape ?? this.customIconShape,
      customShortcutLabel: customShortcutLabel ?? this.customShortcutLabel,
      ownerName: ownerName ?? this.ownerName,
      activeSoundVolumes: activeSoundVolumes ?? this.activeSoundVolumes,
      savedSoundPresets: savedSoundPresets ?? this.savedSoundPresets,
      customAudioTracks: customAudioTracks ?? this.customAudioTracks,
      activeCustomTrackId: clearActiveCustomTrackId
          ? null
          : (activeCustomTrackId ?? this.activeCustomTrackId),
      customMusicVolume: customMusicVolume ?? this.customMusicVolume,
      loopCustomMusic: loopCustomMusic ?? this.loopCustomMusic,
      playCustomMusicOnlyInFocus:
          playCustomMusicOnlyInFocus ?? this.playCustomMusicOnlyInFocus,
      customAlarmPath: customAlarmPath ?? this.customAlarmPath,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      appLockHardMode: appLockHardMode ?? this.appLockHardMode,
      lockedAppPackages: lockedAppPackages ?? this.lockedAppPackages,
    );
  }

  Map<String, dynamic> toJson() => {
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'sessionsBeforeLongBreak': sessionsBeforeLongBreak,
        'dailyGoalSessions': dailyGoalSessions,
        'activePresetId': activePresetId,
        'isFlowtimeMode': isFlowtimeMode,
        'autoStartBreak': autoStartBreak,
        'autoStartFocus': autoStartFocus,
        'keepScreenAwake': keepScreenAwake,
        'strictFocusMode': strictFocusMode,
        'playAmbientOnlyInFocus': playAmbientOnlyInFocus,
        'tickSoundEnabled': tickSoundEnabled,
        'halfwayChimeEnabled': halfwayChimeEnabled,
        'alarmSoundId': alarmSoundId,
        'alarmVolume': alarmVolume,
        'vibrateEnabled': vibrateEnabled,
        'notificationsEnabled': notificationsEnabled,
        'breakBreathingEnabled': breakBreathingEnabled,
        'languageCode': languageCode,
        'accentColorValue': accentColorValue,
        'darkMode': darkMode,
        'amoledBlack': amoledBlack,
        'timerFace': timerFace.name,
        'backgroundType': backgroundType.name,
        'backgroundWallpaperId': backgroundWallpaperId,
        'backgroundShaderId': backgroundShaderId.name,
        'backgroundUrl': backgroundUrl,
        'backgroundLocalPath': backgroundLocalPath,
        'backgroundWebDataUrl': backgroundWebDataUrl,
        'backgroundGradientIndex': backgroundGradientIndex,
        'backgroundBlur': backgroundBlur,
        'backgroundDim': backgroundDim,
        'glassOpacity': glassOpacity,
        'selectedIconId': selectedIconId,
        'customIconPhotoPath': customIconPhotoPath,
        'customIconWebDataUrl': customIconWebDataUrl,
        'customIconUrl': customIconUrl,
        'customIconShape': customIconShape,
        'customShortcutLabel': customShortcutLabel,
        'ownerName': ownerName,
        'activeSoundVolumes': activeSoundVolumes,
        'savedSoundPresets': savedSoundPresets.map((e) => e.toJson()).toList(),
        'customAudioTracks': customAudioTracks.map((e) => e.toJson()).toList(),
        'activeCustomTrackId': activeCustomTrackId,
        'customMusicVolume': customMusicVolume,
        'loopCustomMusic': loopCustomMusic,
        'playCustomMusicOnlyInFocus': playCustomMusicOnlyInFocus,
        'customAlarmPath': customAlarmPath,
        'appLockEnabled': appLockEnabled,
        'appLockHardMode': appLockHardMode,
        'lockedAppPackages': lockedAppPackages,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    const def = AppSettings();
    return AppSettings(
      focusMinutes: json['focusMinutes'] as int? ?? def.focusMinutes,
      shortBreakMinutes: json['shortBreakMinutes'] as int? ?? def.shortBreakMinutes,
      longBreakMinutes: json['longBreakMinutes'] as int? ?? def.longBreakMinutes,
      sessionsBeforeLongBreak: json['sessionsBeforeLongBreak'] as int? ?? def.sessionsBeforeLongBreak,
      dailyGoalSessions: json['dailyGoalSessions'] as int? ?? def.dailyGoalSessions,
      activePresetId: json['activePresetId'] as String? ?? def.activePresetId,
      isFlowtimeMode: json['isFlowtimeMode'] as bool? ?? def.isFlowtimeMode,
      autoStartBreak: json['autoStartBreak'] as bool? ?? def.autoStartBreak,
      autoStartFocus: json['autoStartFocus'] as bool? ?? def.autoStartFocus,
      keepScreenAwake: json['keepScreenAwake'] as bool? ?? def.keepScreenAwake,
      strictFocusMode: json['strictFocusMode'] as bool? ?? def.strictFocusMode,
      playAmbientOnlyInFocus: json['playAmbientOnlyInFocus'] as bool? ?? def.playAmbientOnlyInFocus,
      tickSoundEnabled: json['tickSoundEnabled'] as bool? ?? def.tickSoundEnabled,
      halfwayChimeEnabled: json['halfwayChimeEnabled'] as bool? ?? def.halfwayChimeEnabled,
      alarmSoundId: json['alarmSoundId'] as String? ?? def.alarmSoundId,
      alarmVolume: (json['alarmVolume'] as num?)?.toDouble() ?? def.alarmVolume,
      vibrateEnabled: json['vibrateEnabled'] as bool? ?? def.vibrateEnabled,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? def.notificationsEnabled,
      breakBreathingEnabled: json['breakBreathingEnabled'] as bool? ?? def.breakBreathingEnabled,
      languageCode: json['languageCode'] as String? ?? def.languageCode,
      accentColorValue: json['accentColorValue'] as int? ?? def.accentColorValue,
      darkMode: json['darkMode'] as bool? ?? def.darkMode,
      amoledBlack: json['amoledBlack'] as bool? ?? def.amoledBlack,
      timerFace: TimerFaceStyle.values.firstWhere(
        (e) => e.name == json['timerFace'],
        orElse: () => def.timerFace,
      ),
      backgroundType: BackgroundType.values.firstWhere(
        (e) => e.name == json['backgroundType'],
        orElse: () => def.backgroundType,
      ),
      backgroundWallpaperId: json['backgroundWallpaperId'] as String? ?? def.backgroundWallpaperId,
      backgroundShaderId: LiveShaderStyle.values.firstWhere(
        (e) => e.name == json['backgroundShaderId'],
        orElse: () => def.backgroundShaderId,
      ),
      backgroundUrl: json['backgroundUrl'] as String? ?? '',
      backgroundLocalPath: json['backgroundLocalPath'] as String? ?? '',
      backgroundWebDataUrl: json['backgroundWebDataUrl'] as String? ?? '',
      backgroundGradientIndex: json['backgroundGradientIndex'] as int? ?? 0,
      backgroundBlur: (json['backgroundBlur'] as num?)?.toDouble() ?? 0.0,
      backgroundDim: (json['backgroundDim'] as num?)?.toDouble() ?? 0.42,
      glassOpacity: (json['glassOpacity'] as num?)?.toDouble() ?? 0.14,
      selectedIconId: json['selectedIconId'] as String? ?? def.selectedIconId,
      customIconPhotoPath: json['customIconPhotoPath'] as String? ?? '',
      customIconWebDataUrl: json['customIconWebDataUrl'] as String? ?? '',
      customIconUrl: json['customIconUrl'] as String? ?? '',
      customIconShape: json['customIconShape'] as String? ?? 'squircle',
      customShortcutLabel: json['customShortcutLabel'] as String? ?? 'برومودورو',
      ownerName: json['ownerName'] as String? ?? 'حسين علي',
      activeSoundVolumes: (json['activeSoundVolumes'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toDouble())),
      savedSoundPresets: json['savedSoundPresets'] != null
          ? (json['savedSoundPresets'] as List<dynamic>)
              .map((e) => SoundMixPreset.fromJson(e as Map<String, dynamic>))
              .toList()
          : def.savedSoundPresets,
      customAudioTracks: (json['customAudioTracks'] as List<dynamic>? ?? [])
          .map((e) => CustomAudioTrack.fromJson(e as Map<String, dynamic>))
          .toList(),
      activeCustomTrackId: json['activeCustomTrackId'] as String?,
      customMusicVolume: (json['customMusicVolume'] as num?)?.toDouble() ?? 0.78,
      loopCustomMusic: json['loopCustomMusic'] as bool? ?? true,
      playCustomMusicOnlyInFocus: json['playCustomMusicOnlyInFocus'] as bool? ?? false,
      customAlarmPath: json['customAlarmPath'] as String? ?? '',
      appLockEnabled: json['appLockEnabled'] as bool? ?? false,
      appLockHardMode: json['appLockHardMode'] as bool? ?? false,
      lockedAppPackages: (json['lockedAppPackages'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  String encode() => jsonEncode(toJson());
  factory AppSettings.decode(String raw) =>
      AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

class CustomAudioTrack {
  final String id;
  final String title;
  final String sourcePath;
  final bool isUrl;
  final String mime;
  final DateTime addedAt;

  const CustomAudioTrack({
    required this.id,
    required this.title,
    required this.sourcePath,
    this.isUrl = false,
    this.mime = 'audio/mpeg',
    required this.addedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'sourcePath': sourcePath,
        'isUrl': isUrl,
        'mime': mime,
        'addedAt': addedAt.toIso8601String(),
      };

  factory CustomAudioTrack.fromJson(Map<String, dynamic> json) => CustomAudioTrack(
        id: json['id'] as String,
        title: json['title'] as String,
        sourcePath: json['sourcePath'] as String,
        isUrl: json['isUrl'] as bool? ?? false,
        mime: json['mime'] as String? ?? 'audio/mpeg',
        addedAt: DateTime.tryParse(json['addedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class InstalledAppEntry {
  final String packageName;
  final String appName;
  final List<int>? iconBytes;

  const InstalledAppEntry({
    required this.packageName,
    required this.appName,
    this.iconBytes,
  });
}

class FocusBadge {
  final String id;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const FocusBadge({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.icon,
    required this.color,
    required this.unlocked,
  });
}
