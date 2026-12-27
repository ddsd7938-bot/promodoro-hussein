import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';
import '../widgets/brand_icon_widget.dart';
import '../widgets/glass_card.dart';
import '../widgets/timer_faces.dart';
import 'blocker_screen.dart';

class TimerScreen extends StatefulWidget {
  final AppController controller;
  final VoidCallback onOpenStudioBackground;
  final VoidCallback onOpenSounds;

  const TimerScreen({
    super.key,
    required this.controller,
    required this.onOpenStudioBackground,
    required this.onOpenSounds,
  });

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  String? _shownCompletionId;

  @override
  void didUpdateWidget(covariant TimerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkPendingCompletion();
  }

  void _checkPendingCompletion() {
    final rec = widget.controller.justCompletedSession;
    if (rec != null && rec.id != _shownCompletionId) {
      _shownCompletionId = rec.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showCompletionModal(rec);
      });
    }
  }

  String _formatSeconds(int totalSeconds) {
    final hrs = totalSeconds ~/ 3600;
    final mins = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;
    final mStr = mins.toString().padLeft(2, '0');
    final sStr = secs.toString().padLeft(2, '0');
    if (hrs > 0) {
      return '${hrs.toString().padLeft(2, '0')}:$mStr:$sStr';
    }
    return '$mStr:$sStr';
  }

  String _finishTimeText(bool isAr) {
    if (widget.controller.isFlowtimeActive) {
      final earned = (widget.controller.flowElapsedSeconds / 60 / 5).round().clamp(1, 60);
      return isAr ? 'استراحة مكتسبة: $earned د' : 'Earned break: ${earned}m';
    }
    final end = DateTime.now().add(Duration(seconds: widget.controller.remainingSeconds));
    final h12 = end.hour % 12 == 0 ? 12 : end.hour % 12;
    final m = end.minute.toString().padLeft(2, '0');
    final ampm = isAr ? (end.hour >= 12 ? 'م' : 'ص') : (end.hour >= 12 ? 'PM' : 'AM');
    return isAr ? 'ينتهي $h12:$m $ampm' : 'Ends at $h12:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    _checkPendingCompletion();
    final c = widget.controller;
    final s = c.settings;
    final isAr = s.languageCode == 'ar';
    final l = AppStrings(isAr);
    final isDark = s.darkMode;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(s.accentColorValue);
    final phaseColor = c.phase == TimerPhase.focus
        ? accent
        : (c.phase == TimerPhase.shortBreak
            ? const Color(0xFF10F5B4)
            : const Color(0xFF38BDF8));

    final displayTime = c.isFlowtimeActive
        ? _formatSeconds(c.flowElapsedSeconds)
        : _formatSeconds(c.remainingSeconds);

    final phaseLabel = c.isFlowtimeActive
        ? l.flowtimePhase
        : c.phase == TimerPhase.focus
            ? l.focusPhase
            : c.phase == TimerPhase.shortBreak
                ? l.shortBreakPhase
                : l.longBreakPhase;

    final activeSoundCount = s.activeSoundVolumes.values.where((v) => v > 0.02).length;

    if (c.zenMode) {
      return SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TimerFaceDisplay(
                      style: s.timerFace,
                      progress: c.phaseProgress,
                      formattedTime: displayTime,
                      phaseLabel: phaseLabel,
                      finishTimeLabel: _finishTimeText(isAr),
                      accentColor: phaseColor,
                      isRunning: c.isRunning,
                      isBreak: c.phase != TimerPhase.focus,
                      isDark: isDark,
                      isAr: isAr,
                      breathingGuideEnabled: s.breakBreathingEnabled,
                    ),
                    const SizedBox(height: 28),
                    _buildControlDeck(c, phaseColor, fg, isDark, isAr, l),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: fg.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${l.appName} • ${s.ownerName}',
                      style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.8)),
                    ),
                  ),
                  IconButton(
                    tooltip: isAr ? 'إغلاق وضع التركيز الكامل' : 'Exit Fullscreen',
                    onPressed: () => c.toggleZenMode(false),
                    icon: Icon(Icons.fullscreen_exit_rounded, color: fg),
                    style: IconButton.styleFrom(
                      backgroundColor: fg.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
        child: Column(
          children: [
            // Top Brand Bar
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showAboutOwnerSheet(context, c, isDark, isAr),
                    child: Row(
                      children: [
                        BrandIconWidget(controller: c, size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18.5,
                                  fontWeight: FontWeight.w800,
                                  color: fg,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.6),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      s.ownerName,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? Colors.white : accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      isAr
                                          ? 'م.${c.focusLevel} • ${c.todayFocusSessionsCount}/${s.dailyGoalSessions}'
                                          : 'Lv.${c.focusLevel} • ${c.todayFocusSessionsCount}/${s.dailyGoalSessions}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: fg.withValues(alpha: 0.72),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _QuickIconButton(
                  icon: Icons.wallpaper_rounded,
                  tooltip: isAr ? 'تغيير الخلفية' : 'Background',
                  fg: fg,
                  onTap: widget.onOpenStudioBackground,
                ),
                const SizedBox(width: 4),
                _QuickIconButton(
                  icon: Icons.music_note_rounded,
                  tooltip: isAr ? 'الموسيقى والأصوات' : 'Music & Sounds',
                  fg: fg,
                  badgeActive: (activeSoundCount > 0 && !c.audioEngine.isMuted) ||
                      c.audioEngine.isCustomPlaying,
                  accent: phaseColor,
                  onTap: widget.onOpenSounds,
                ),
                const SizedBox(width: 4),
                _QuickIconButton(
                  icon: (s.appLockEnabled || s.strictFocusMode)
                      ? Icons.lock_rounded
                      : Icons.lock_open_rounded,
                  tooltip: isAr ? 'قفل التطبيقات أثناء الدراسة' : 'Focus App Blocker',
                  fg: (s.appLockEnabled || s.strictFocusMode) ? phaseColor : fg,
                  badgeActive: s.appLockEnabled || s.strictFocusMode,
                  accent: phaseColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AppBlockerScreen(controller: c),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                _QuickIconButton(
                  icon: Icons.fullscreen_rounded,
                  tooltip: isAr ? 'وضع التركيز الكامل' : 'Fullscreen Zen',
                  fg: fg,
                  onTap: () => c.toggleZenMode(true),
                ),
              ],
            ),

            if (c.strictWarningPending) ...[
              const SizedBox(height: 12),
              GlassCard(
                isDark: isDark,
                opacity: s.glassOpacity,
                borderColor: Colors.amber.withValues(alpha: 0.6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.amber),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isAr
                            ? 'تذكير الصرامة: غادرت التطبيق أثناء التركيز (${c.strictDistractions} مرات). استعد تركيزك الآن!'
                            : 'Strict alert: You left the app during focus (${c.strictDistractions}x). Stay locked in!',
                        style: TextStyle(fontSize: 12.5, color: fg),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 18, color: fg),
                      onPressed: c.dismissStrictWarning,
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Phase Switcher + Cycle Dots
            GlassCard(
              isDark: isDark,
              opacity: s.glassOpacity,
              borderRadius: 18,
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  _PhaseTab(
                    label: isAr ? 'التركيز' : 'Focus',
                    selected: c.phase == TimerPhase.focus,
                    color: accent,
                    fg: fg,
                    onTap: () => c.selectPhaseManually(TimerPhase.focus),
                  ),
                  _PhaseTab(
                    label: isAr ? 'استراحة قصيرة' : 'Short Break',
                    selected: c.phase == TimerPhase.shortBreak,
                    color: const Color(0xFF10F5B4),
                    fg: fg,
                    onTap: () => c.selectPhaseManually(TimerPhase.shortBreak),
                  ),
                  _PhaseTab(
                    label: isAr ? 'استراحة طويلة' : 'Long Break',
                    selected: c.phase == TimerPhase.longBreak,
                    color: const Color(0xFF38BDF8),
                    fg: fg,
                    onTap: () => c.selectPhaseManually(TimerPhase.longBreak),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Presets Horizontal Strip
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final preset in TimerPreset.defaults)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: Text(
                          isAr ? preset.nameAr : preset.nameEn,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: s.activePresetId == preset.id
                                ? Colors.white
                                : fg.withValues(alpha: 0.85),
                          ),
                        ),
                        selected: s.activePresetId == preset.id,
                        selectedColor: phaseColor,
                        backgroundColor: fg.withValues(alpha: 0.08),
                        side: BorderSide(
                          color: s.activePresetId == preset.id
                              ? phaseColor
                              : fg.withValues(alpha: 0.14),
                        ),
                        showCheckmark: false,
                        onSelected: (_) => c.applyTimerPreset(preset),
                      ),
                    ),
                  ActionChip(
                    avatar: Icon(Icons.tune_rounded, size: 15, color: phaseColor),
                    label: Text(
                      isAr ? 'تخصيص الوقت' : 'Custom Time',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: phaseColor,
                      ),
                    ),
                    backgroundColor: phaseColor.withValues(alpha: 0.14),
                    side: BorderSide(color: phaseColor.withValues(alpha: 0.45)),
                    onPressed: () => _openCustomTimeSheet(context, c, isDark, isAr),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Hero Timer Card
            GlassCard(
              isDark: isDark,
              opacity: s.glassOpacity,
              borderRadius: 28,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Column(
                children: [
                  // Cycle Round Dots + Face Switcher
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          for (int i = 0; i < s.sessionsBeforeLongBreak; i++)
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsetsDirectional.only(end: 6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < (c.completedFocusRoundsInCycle % s.sessionsBeforeLongBreak)
                                    ? phaseColor
                                    : fg.withValues(alpha: 0.18),
                                border: i == (c.completedFocusRoundsInCycle % s.sessionsBeforeLongBreak) &&
                                        c.phase == TimerPhase.focus
                                    ? Border.all(color: phaseColor, width: 2)
                                    : null,
                              ),
                            ),
                          const SizedBox(width: 4),
                          Text(
                            isAr
                                ? 'جولة ${(c.completedFocusRoundsInCycle % s.sessionsBeforeLongBreak) + 1}/${s.sessionsBeforeLongBreak}'
                                : 'Round ${(c.completedFocusRoundsInCycle % s.sessionsBeforeLongBreak) + 1}/${s.sessionsBeforeLongBreak}',
                            style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.65)),
                          ),
                        ],
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          final faces = TimerFaceStyle.values;
                          final next = faces[(s.timerFace.index + 1) % faces.length];
                          c.updateSettings((st) => st.copyWith(timerFace: next));
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: fg.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.style_rounded, size: 14, color: phaseColor),
                              const SizedBox(width: 5),
                              Text(
                                _faceName(s.timerFace, isAr),
                                style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.85)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Timer Face
                  GestureDetector(
                    onTap: () {
                      if (!c.isRunning && !c.isFlowtimeActive) {
                        _openCustomTimeSheet(context, c, isDark, isAr);
                      }
                    },
                    child: TimerFaceDisplay(
                      style: s.timerFace,
                      progress: c.phaseProgress,
                      formattedTime: displayTime,
                      phaseLabel: phaseLabel,
                      finishTimeLabel: _finishTimeText(isAr),
                      accentColor: phaseColor,
                      isRunning: c.isRunning,
                      isBreak: c.phase != TimerPhase.focus,
                      isDark: isDark,
                      isAr: isAr,
                      breathingGuideEnabled: s.breakBreathingEnabled,
                    ),
                  ),

                  // Quick time adjustments
                  if (!c.isFlowtimeActive) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MiniAdjustPill(
                          label: '-1 ${isAr ? "د" : "m"}',
                          fg: fg,
                          onTap: () => c.adjustTimeSeconds(-60),
                        ),
                        const SizedBox(width: 8),
                        _MiniAdjustPill(
                          label: '+1 ${isAr ? "د" : "m"}',
                          fg: fg,
                          onTap: () => c.adjustTimeSeconds(60),
                        ),
                        const SizedBox(width: 8),
                        _MiniAdjustPill(
                          label: '+5 ${isAr ? "د" : "m"}',
                          fg: fg,
                          onTap: () => c.adjustTimeSeconds(300),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 18),
                  _buildControlDeck(c, phaseColor, fg, isDark, isAr, l),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Active Task Banner
            GlassCard(
              isDark: isDark,
              opacity: s.glassOpacity,
              borderRadius: 20,
              onTap: () => _openTaskPickerSheet(context, c, isDark, isAr),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (c.activeTask != null
                              ? TaskCategory.byId(c.activeTask!.categoryId).color
                              : phaseColor)
                          .withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      c.activeTask != null
                          ? TaskCategory.byId(c.activeTask!.categoryId).icon
                          : Icons.flag_rounded,
                      color: c.activeTask != null
                          ? TaskCategory.byId(c.activeTask!.categoryId).color
                          : phaseColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr ? 'المهمة الحالية' : 'Current Task',
                          style: TextStyle(
                            fontSize: 11,
                            color: fg.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          c.activeTask?.title ??
                              (isAr ? 'اضغط لاختيار مهمة أو كتابتها' : 'Tap to pick or create a task'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (c.activeTask != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: phaseColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '🍅 ${c.activeTask!.completedPomodoros}/${c.activeTask!.estimatedPomodoros}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ),
                  const SizedBox(width: 6),
                  Icon(Icons.swap_horiz_rounded, color: fg.withValues(alpha: 0.6)),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // App Blocker & Custom Music Quick Strip
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    isDark: isDark,
                    opacity: s.glassOpacity,
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    borderColor: c.isAppLockCurrentlyActive
                        ? const Color(0xFF10F5B4).withValues(alpha: 0.6)
                        : null,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AppBlockerScreen(controller: c),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(
                          s.appLockEnabled ? Icons.lock_rounded : Icons.lock_open_rounded,
                          size: 18,
                          color: c.isAppLockCurrentlyActive
                              ? const Color(0xFF10F5B4)
                              : phaseColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr ? 'قفل التطبيقات' : 'App Lock',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: fg,
                                ),
                              ),
                              Text(
                                s.appLockEnabled
                                    ? (isAr
                                        ? '${s.lockedAppPackages.length} تطبيق محدد'
                                        : '${s.lockedAppPackages.length} selected')
                                    : (isAr ? 'اضغط للتحديد' : 'Tap to setup'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: fg.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GlassCard(
                    isDark: isDark,
                    opacity: s.glassOpacity,
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    borderColor: c.audioEngine.isCustomPlaying
                        ? phaseColor.withValues(alpha: 0.65)
                        : null,
                    onTap: () {
                      if (c.activeCustomTrack != null) {
                        c.togglePlayPauseCustomTrack();
                      } else {
                        widget.onOpenSounds();
                      }
                    },
                    child: Row(
                      children: [
                        Icon(
                          c.activeCustomTrack != null
                              ? (c.audioEngine.isCustomPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_filled_rounded)
                              : Icons.library_music_rounded,
                          size: 20,
                          color: phaseColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.activeCustomTrack?.title ??
                                    (isAr ? 'أضف موسيقاك' : 'Add Music'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: fg,
                                ),
                              ),
                              Text(
                                c.activeCustomTrack != null
                                    ? (c.audioEngine.isCustomPlaying
                                        ? (isAr ? 'قيد التشغيل' : 'Playing')
                                        : (isAr ? 'اضغط للتشغيل' : 'Tap to play'))
                                    : (isAr ? 'ملفات صوتية من جهازك' : 'Custom MP3/WAV'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: fg.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlDeck(
    AppController c,
    Color phaseColor,
    Color fg,
    bool isDark,
    bool isAr,
    AppStrings l,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          onPressed: c.resetTimer,
          tooltip: l.reset,
          icon: Icon(Icons.refresh_rounded, color: fg),
          style: IconButton.styleFrom(
            backgroundColor: fg.withValues(alpha: 0.10),
            minimumSize: const Size(50, 50),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: FilledButton.icon(
            onPressed: c.toggleStartPause,
            icon: Icon(
              c.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 28,
            ),
            label: Text(
              c.isRunning
                  ? l.pause
                  : (c.remainingSeconds < c.totalPhaseSeconds && !c.isFlowtimeActive
                      ? l.resume
                      : l.start),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: phaseColor,
              foregroundColor:
                  phaseColor.computeLuminance() > 0.6 ? Colors.black : Colors.white,
              minimumSize: const Size(160, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 6,
              shadowColor: phaseColor.withValues(alpha: 0.45),
            ),
          ),
        ),
        const SizedBox(width: 14),
        if (c.isFlowtimeActive && c.flowElapsedSeconds >= 10)
          IconButton.filledTonal(
            onPressed: c.finishFlowtimeSession,
            tooltip: l.finishAndBreak,
            icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF10F5B4)),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF10F5B4).withValues(alpha: 0.18),
              minimumSize: const Size(50, 50),
            ),
          )
        else
          IconButton.filledTonal(
            onPressed: c.skipPhase,
            tooltip: l.skip,
            icon: Icon(Icons.skip_next_rounded, color: fg),
            style: IconButton.styleFrom(
              backgroundColor: fg.withValues(alpha: 0.10),
              minimumSize: const Size(50, 50),
            ),
          ),
      ],
    );
  }

  String _faceName(TimerFaceStyle style, bool isAr) {
    switch (style) {
      case TimerFaceStyle.neonRing:
        return isAr ? 'حلقة نيون' : 'Neon Ring';
      case TimerFaceStyle.flipClock:
        return isAr ? 'ساعة قلابة' : 'Flip Clock';
      case TimerFaceStyle.ultraMinimal:
        return isAr ? 'بسيط عملاق' : 'Minimal';
      case TimerFaceStyle.breathingOrb:
        return isAr ? 'دائرة تنفس' : 'Breathing Orb';
    }
  }

  void _openCustomTimeSheet(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr,
  ) {
    var focus = c.settings.focusMinutes;
    var shortB = c.settings.shortBreakMinutes;
    var longB = c.settings.longBreakMinutes;
    var rounds = c.settings.sessionsBeforeLongBreak;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final fg = isDark ? Colors.white : const Color(0xFF0F172A);
          final accent = Color(c.settings.accentColorValue);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isAr ? 'تخصيص أوقات التركيز والاستراحة' : 'Customize Focus & Breaks',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: fg),
                ),
                const SizedBox(height: 18),
                _SliderRow(
                  label: isAr ? 'مدة التركيز' : 'Focus Duration',
                  valueLabel: '$focus ${isAr ? "دقيقة" : "min"}',
                  value: focus.toDouble(),
                  min: 1,
                  max: 180,
                  accent: accent,
                  fg: fg,
                  onChanged: (v) => setModalState(() => focus = v.round()),
                ),
                _SliderRow(
                  label: isAr ? 'استراحة قصيرة' : 'Short Break',
                  valueLabel: '$shortB ${isAr ? "دقيقة" : "min"}',
                  value: shortB.toDouble(),
                  min: 1,
                  max: 60,
                  accent: const Color(0xFF10F5B4),
                  fg: fg,
                  onChanged: (v) => setModalState(() => shortB = v.round()),
                ),
                _SliderRow(
                  label: isAr ? 'استراحة طويلة' : 'Long Break',
                  valueLabel: '$longB ${isAr ? "دقيقة" : "min"}',
                  value: longB.toDouble(),
                  min: 5,
                  max: 90,
                  accent: const Color(0xFF38BDF8),
                  fg: fg,
                  onChanged: (v) => setModalState(() => longB = v.round()),
                ),
                _SliderRow(
                  label: isAr ? 'جولات قبل الاستراحة الطويلة' : 'Sessions before Long Break',
                  valueLabel: '$rounds ${isAr ? "جولات" : "rounds"}',
                  value: rounds.toDouble(),
                  min: 2,
                  max: 10,
                  accent: const Color(0xFFF6C95F),
                  fg: fg,
                  onChanged: (v) => setModalState(() => rounds = v.round()),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      c.updateSettings((s) => s.copyWith(
                            activePresetId: 'custom',
                            isFlowtimeMode: false,
                            focusMinutes: focus,
                            shortBreakMinutes: shortB,
                            longBreakMinutes: longB,
                            sessionsBeforeLongBreak: rounds,
                          ));
                      Navigator.pop(ctx);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isAr ? 'حفظ وتطبيق الأوقات' : 'Apply Custom Schedule',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openTaskPickerSheet(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr,
  ) {
    final quickCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        final fg = isDark ? Colors.white : const Color(0xFF0F172A);
        final accent = Color(c.settings.accentColorValue);
        final openTasks = c.tasks.where((t) => !t.isCompleted).toList();
        return Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            16,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isAr ? 'اختر مهمة التركيز' : 'Select Focus Task',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: fg),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quickCtrl,
                      style: TextStyle(color: fg),
                      decoration: InputDecoration(
                        hintText: isAr ? 'أضف مهمة سريعة الآن...' : 'Quick add task...',
                        hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: fg.withValues(alpha: 0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      final txt = quickCtrl.text.trim();
                      if (txt.isEmpty) return;
                      await c.addTask(title: txt);
                      if (c.tasks.isNotEmpty) {
                        c.selectActiveTask(c.tasks.first.id);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      minimumSize: const Size(52, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: openTasks.length,
                  itemBuilder: (_, idx) {
                    final t = openTasks[idx];
                    final cat = TaskCategory.byId(t.categoryId);
                    final selected = c.activeTaskId == t.id;
                    return ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      tileColor: selected ? accent.withValues(alpha: 0.14) : null,
                      leading: Icon(cat.icon, color: cat.color),
                      title: Text(
                        t.title,
                        style: TextStyle(
                          color: fg,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      trailing: Text(
                        '🍅 ${t.completedPomodoros}/${t.estimatedPomodoros}',
                        style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12.5),
                      ),
                      onTap: () {
                        c.selectActiveTask(t.id);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCompletionModal(SessionRecord rec) {
    final c = widget.controller;
    final isDark = c.settings.darkMode;
    final isAr = c.settings.languageCode == 'ar';
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(c.settings.accentColorValue);
    final noteCtrl = TextEditingController();
    String selectedMood = 'deep';

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 26,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                rec.phase == TimerPhase.focus
                    ? Icons.celebration_rounded
                    : Icons.bolt_rounded,
                size: 46,
                color: accent,
              ),
              const SizedBox(height: 8),
              Text(
                rec.phase == TimerPhase.focus
                    ? (isAr ? 'أحسنت يا ${c.settings.ownerName}! 🎉' : 'Awesome Focus! 🎉')
                    : (isAr ? 'انتهت الاستراحة!' : 'Break Complete!'),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: fg),
              ),
              const SizedBox(height: 6),
              Text(
                rec.phase == TimerPhase.focus
                    ? (isAr
                        ? 'أتممت ${(rec.durationSeconds / 60).round()} دقيقة تركيز. أرح عينيك 20 ثانية واشرب كوب ماء.'
                        : 'Completed ${(rec.durationSeconds / 60).round()}m of focus. Rest your eyes & hydrate!')
                    : (isAr ? 'حان وقت الجولة التالية بنشاط' : 'Ready for your next deep round!'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: fg.withValues(alpha: 0.72)),
              ),
              if (rec.phase == TimerPhase.focus) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _MoodChip(
                      emoji: '🔥',
                      label: isAr ? 'تركيز عميق' : 'Deep',
                      selected: selectedMood == 'deep',
                      accent: accent,
                      fg: fg,
                      onTap: () => setModalState(() => selectedMood = 'deep'),
                    ),
                    const SizedBox(width: 8),
                    _MoodChip(
                      emoji: '👍',
                      label: isAr ? 'جيد' : 'Good',
                      selected: selectedMood == 'good',
                      accent: accent,
                      fg: fg,
                      onTap: () => setModalState(() => selectedMood = 'good'),
                    ),
                    const SizedBox(width: 8),
                    _MoodChip(
                      emoji: '😴',
                      label: isAr ? 'متعب' : 'Tired',
                      selected: selectedMood == 'tired',
                      accent: accent,
                      fg: fg,
                      onTap: () => setModalState(() => selectedMood = 'tired'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  style: TextStyle(color: fg, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: isAr ? 'ملاحظة سريعة حول ما أنجزته (اختياري)...' : 'Quick note (optional)...',
                    hintStyle: TextStyle(color: fg.withValues(alpha: 0.45)),
                    filled: true,
                    fillColor: fg.withValues(alpha: 0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        c.updateSessionFeedback(
                          rec.id,
                          mood: selectedMood,
                          note: noteCtrl.text.trim(),
                        );
                        c.clearCompletedModal();
                        Navigator.pop(ctx);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(isAr ? 'حفظ' : 'Save'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () {
                        c.updateSessionFeedback(
                          rec.id,
                          mood: selectedMood,
                          note: noteCtrl.text.trim(),
                        );
                        c.clearCompletedModal();
                        Navigator.pop(ctx);
                        c.startTimer();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        c.phase == TimerPhase.focus
                            ? (isAr ? 'ابدأ الجلسة التالية' : 'Start Focus')
                            : (isAr ? 'ابدأ الاستراحة الآن' : 'Start Break'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() => c.clearCompletedModal());
  }

  void _showAboutOwnerSheet(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr,
  ) {
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(c.settings.accentColorValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandIconWidget(controller: c, size: 78),
            const SizedBox(height: 14),
            Text(
              isAr ? 'برومودورو' : 'Promodoro',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: fg),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                isAr ? 'بواسطة ${c.settings.ownerName}' : 'By ${c.settings.ownerName}',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: accent),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isAr
                  ? 'نسخة احترافية شاملة لإدارة الوقت والتركيز العميق، مع تخصيص الأيقونة والخلفيات والمؤثرات الصوتية والإحصائيات المتقدمة.'
                  : 'Complete focus & productivity suite with custom icons, internet/gallery backgrounds, ambient soundscapes, and deep analytics.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.75)),
            ),
            const SizedBox(height: 14),
            Text(
              'v1.0.0 • ${c.totalFocusSessionsCount} ${isAr ? "جلسة مكتملة" : "sessions"}',
              style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.5)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إغلاق' : 'Close'),
          ),
        ],
      ),
    );
  }
}

class _QuickIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color fg;
  final bool badgeActive;
  final Color? accent;
  final VoidCallback onTap;

  const _QuickIconButton({
    required this.icon,
    required this.tooltip,
    required this.fg,
    required this.onTap,
    this.badgeActive = false,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          icon: Icon(icon, size: 19, color: fg),
          style: IconButton.styleFrom(
            backgroundColor: fg.withValues(alpha: 0.08),
            minimumSize: const Size(34, 34),
            fixedSize: const Size(34, 34),
            padding: EdgeInsets.zero,
          ),
        ),
        if (badgeActive)
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: accent ?? const Color(0xFF10F5B4),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

class _PhaseTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final Color fg;
  final VoidCallback onTap;

  const _PhaseTab({
    required this.label,
    required this.selected,
    required this.color,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.22) : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected ? color.withValues(alpha: 0.55) : Colors.transparent,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? color : fg.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniAdjustPill extends StatelessWidget {
  final String label;
  final Color fg;
  final VoidCallback onTap;

  const _MiniAdjustPill({
    required this.label,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: fg.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withValues(alpha: 0.12)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: fg.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final Color accent;
  final Color fg;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.accent,
    required this.fg,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 13.5, color: fg.withValues(alpha: 0.85))),
            Text(
              valueLabel,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: accent),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: (max - min).round(),
          activeColor: accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final Color accent;
  final Color fg;
  final VoidCallback onTap;

  const _MoodChip({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.accent,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text('$emoji $label', style: TextStyle(color: fg, fontSize: 12.5)),
      selected: selected,
      selectedColor: accent.withValues(alpha: 0.25),
      backgroundColor: fg.withValues(alpha: 0.08),
      side: BorderSide(color: selected ? accent : Colors.transparent),
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}
