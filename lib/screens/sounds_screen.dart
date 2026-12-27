import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';
import '../widgets/glass_card.dart';

class SoundsScreen extends StatelessWidget {
  final AppController controller;

  const SoundsScreen({super.key, required this.controller});

  String _fmtDur(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.settings;
    final isAr = s.languageCode == 'ar';
    final isDark = s.darkMode;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(s.accentColorValue);
    final activeCount = s.activeSoundVolumes.values.where((v) => v > 0.02).length;
    final activeCustom = c.activeCustomTrack;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 125),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'الصوتيات وموسيقى التركيز' : 'Music & Focus Soundscapes',
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: fg),
                    ),
                    Text(
                      isAr
                          ? 'شغّل ملفاتك الصوتية الخاصة أو امزج أصوات الطبيعة بدون إنترنت'
                          : 'Play your own audio files or mix offline ambient soundscapes',
                      style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.62)),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: isAr ? 'كتم / تشغيل الكل' : 'Mute / Unmute All',
                onPressed: c.toggleMuteAllSounds,
                icon: Icon(
                  c.audioEngine.isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  color: c.audioEngine.isMuted ? Colors.redAccent : accent,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: fg.withValues(alpha: 0.1),
                ),
              ),
              if (activeCount > 0) ...[
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip: isAr ? 'إيقاف أصوات الطبيعة' : 'Stop Ambient',
                  onPressed: c.clearAllAmbientSounds,
                  icon: Icon(Icons.stop_rounded, color: fg),
                  style: IconButton.styleFrom(
                    backgroundColor: fg.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 14),

          // =========================================================
          // CUSTOM MUSIC & AUDIO FILES FROM DEVICE / URL
          // =========================================================
          Row(
            children: [
              Icon(Icons.library_music_rounded, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isAr ? 'موسيقاك وملفاتك الصوتية الخاصة' : 'Your Custom Music & Audio',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: fg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            borderColor: c.audioEngine.isCustomPlaying
                ? accent.withValues(alpha: 0.65)
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          final added = await c.pickCustomAudioFiles();
                          if (context.mounted && added > 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isAr
                                    ? 'تمت إضافة $added مقطع صوتي من جهازك!'
                                    : 'Added $added audio file(s)!'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.audio_file_rounded, size: 18),
                        label: Text(
                          isAr ? 'إضافة ملف صوتي (MP3/WAV)' : 'Add Audio File',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor:
                              accent.computeLuminance() > 0.6 ? Colors.black : Colors.white,
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _openAddAudioUrlDialog(context, c, isDark, isAr),
                      icon: const Icon(Icons.link_rounded, size: 18),
                      label: Text(isAr ? 'رابط' : 'URL', style: const TextStyle(fontSize: 12.5)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                      ),
                    ),
                  ],
                ),

                if (activeCustom != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: fg.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.music_note_rounded, color: accent),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeCustom.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: fg,
                                    ),
                                  ),
                                  Text(
                                    '${_fmtDur(c.audioEngine.customPosition)} / ${_fmtDur(c.audioEngine.customDuration)}',
                                    style: TextStyle(
                                      fontFamily: 'IBMPlexMono',
                                      fontSize: 11,
                                      color: fg.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: isAr ? 'تكرار المقطع' : 'Loop Track',
                              onPressed: () => c.setLoopCustomMusic(!s.loopCustomMusic),
                              icon: Icon(
                                s.loopCustomMusic
                                    ? Icons.repeat_one_rounded
                                    : Icons.repeat_rounded,
                                color: s.loopCustomMusic ? accent : fg.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                        if (c.audioEngine.customDuration.inSeconds > 0)
                          SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 3.5,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              activeTrackColor: accent,
                              inactiveTrackColor: fg.withValues(alpha: 0.14),
                              thumbColor: accent,
                            ),
                            child: Slider(
                              value: c.audioEngine.customPosition.inSeconds
                                  .clamp(0, c.audioEngine.customDuration.inSeconds)
                                  .toDouble(),
                              max: c.audioEngine.customDuration.inSeconds.toDouble(),
                              onChanged: (v) =>
                                  c.audioEngine.seekCustom(Duration(seconds: v.round())),
                            ),
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: c.playPrevCustomTrack,
                              icon: Icon(Icons.skip_previous_rounded, color: fg),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              onPressed: c.togglePlayPauseCustomTrack,
                              icon: Icon(
                                c.audioEngine.isCustomPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                c.audioEngine.isCustomPlaying
                                    ? (isAr ? 'إيقاف مؤقت' : 'Pause')
                                    : (isAr ? 'تشغيل' : 'Play'),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: c.playNextCustomTrack,
                              icon: Icon(Icons.skip_next_rounded, color: fg),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(Icons.volume_down_rounded,
                                size: 18, color: fg.withValues(alpha: 0.65)),
                            Expanded(
                              child: Slider(
                                value: s.customMusicVolume,
                                activeColor: accent,
                                onChanged: c.setCustomMusicVolume,
                              ),
                            ),
                            Text(
                              '${(s.customMusicVolume * 100).round()}%',
                              style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.7)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      isAr
                          ? 'أضف موسيقى، قرآن، بودكاست أو أي مقطع صوتي من هاتفك للاستماع إليه أثناء جلساتك أو ضبطه كمنبّه!'
                          : 'Add your favorite study music, MP3s, or audio clips from your device!',
                      style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.62)),
                    ),
                  ),

                if (s.customAudioTracks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isAr ? 'تشغيل موسيقاي تلقائياً وقت التركيز فقط' : 'Auto-play custom music during focus only',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg),
                    ),
                    value: s.playCustomMusicOnlyInFocus,
                    activeThumbColor: accent,
                    onChanged: (v) =>
                        c.updateSettings((st) => st.copyWith(playCustomMusicOnlyInFocus: v)),
                  ),
                  const Divider(height: 8),
                  for (final track in s.customAudioTracks)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        s.activeCustomTrackId == track.id && c.audioEngine.isCustomPlaying
                            ? Icons.equalizer_rounded
                            : Icons.audiotrack_rounded,
                        color: s.activeCustomTrackId == track.id ? accent : fg.withValues(alpha: 0.6),
                      ),
                      title: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: s.activeCustomTrackId == track.id
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: fg,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: isAr ? 'تعيين كمنبّه للجلسة' : 'Set as Alarm',
                            icon: Icon(
                              s.customAlarmPath == track.sourcePath
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_none_rounded,
                              size: 19,
                              color: s.customAlarmPath == track.sourcePath
                                  ? Colors.amber
                                  : fg.withValues(alpha: 0.55),
                            ),
                            onPressed: () {
                              if (s.customAlarmPath == track.sourcePath) {
                                c.clearCustomAlarm();
                              } else {
                                c.setCustomAsAlarm(track);
                              }
                            },
                          ),
                          IconButton(
                            tooltip: isAr ? 'حذف' : 'Delete',
                            icon: Icon(Icons.delete_outline_rounded,
                                size: 19, color: Colors.redAccent.withValues(alpha: 0.85)),
                            onPressed: () => c.removeCustomAudioTrack(track.id),
                          ),
                        ],
                      ),
                      onTap: () => c.selectAndPlayCustomTrack(track.id),
                    ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Mix Presets Row
          Text(
            isAr ? 'أصوات الطبيعة والتركيز المدمجة' : 'Built-in Ambient Soundscapes',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: fg),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final preset in s.savedSoundPresets)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ActionChip(
                      avatar: Icon(Icons.graphic_eq_rounded, size: 16, color: accent),
                      label: Text(preset.name, style: TextStyle(fontSize: 12, color: fg)),
                      backgroundColor: fg.withValues(alpha: 0.08),
                      side: BorderSide(color: fg.withValues(alpha: 0.14)),
                      onPressed: () => c.applySoundPreset(preset),
                    ),
                  ),
                if (activeCount > 0)
                  ActionChip(
                    avatar: Icon(Icons.bookmark_add_outlined, size: 16, color: accent),
                    label: Text(
                      isAr ? 'حفظ المزيج الحالي' : 'Save Mix',
                      style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w700),
                    ),
                    backgroundColor: accent.withValues(alpha: 0.14),
                    side: BorderSide(color: accent.withValues(alpha: 0.4)),
                    onPressed: () => _openSaveMixDialog(context, c, isDark, isAr),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Play only in focus switch
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                isAr ? 'تشغيل أصوات الطبيعة أثناء التركيز فقط' : 'Play ambient only while focusing',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
              ),
              subtitle: Text(
                isAr
                    ? 'تتوقف تلقائياً عند الإيقاف المؤقت أو الاستراحة'
                    : 'Auto-pauses during breaks or paused timer',
                style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.6)),
              ),
              value: s.playAmbientOnlyInFocus,
              activeThumbColor: accent,
              onChanged: (v) =>
                  c.updateSettings((st) => st.copyWith(playAmbientOnlyInFocus: v)),
            ),
          ),

          const SizedBox(height: 12),

          // 8 Soundscape Cards
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: SoundTrackItem.all.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.22,
            ),
            itemBuilder: (_, idx) {
              final track = SoundTrackItem.all[idx];
              final vol = s.activeSoundVolumes[track.id] ?? 0.0;
              final active = vol > 0.02;

              return GlassCard(
                isDark: isDark,
                opacity: s.glassOpacity,
                borderColor: active ? track.color.withValues(alpha: 0.7) : null,
                padding: const EdgeInsets.all(12),
                onTap: () => c.setSoundVolume(track.id, active ? 0.0 : 0.6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: track.color.withValues(alpha: active ? 0.28 : 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(track.icon, color: track.color, size: 20),
                        ),
                        Text(
                          active ? '${(vol * 100).round()}%' : (isAr ? 'متوقف' : 'Off'),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: active ? track.color : fg.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      isAr ? track.nameAr : track.nameEn,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                        activeTrackColor: track.color,
                        inactiveTrackColor: fg.withValues(alpha: 0.12),
                        thumbColor: track.color,
                      ),
                      child: Slider(
                        value: vol.clamp(0.0, 1.0),
                        onChanged: (v) => c.setSoundVolume(track.id, v),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 18),

          // Alarm Chime Studio
          Text(
            isAr ? 'نغمة انتهاء الجلسة والتنبيهات' : 'Completion Alarm & Cues',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg),
          ),
          const SizedBox(height: 10),
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              children: [
                if (s.customAlarmPath.isNotEmpty)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_rounded, color: Colors.amber),
                    title: Text(
                      isAr ? 'منبّه مخصص من ملفاتك قيد التفعيل' : 'Custom Alarm Track Active',
                      style: TextStyle(color: fg, fontWeight: FontWeight.w700),
                    ),
                    trailing: TextButton(
                      onPressed: c.clearCustomAlarm,
                      child: Text(isAr ? 'استعادة الافتراضي' : 'Reset'),
                    ),
                  ),
                for (final alarm in AlarmSoundItem.all)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      s.customAlarmPath.isEmpty && s.alarmSoundId == alarm.id
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: s.customAlarmPath.isEmpty && s.alarmSoundId == alarm.id
                          ? accent
                          : fg.withValues(alpha: 0.45),
                    ),
                    title: Text(
                      isAr ? alarm.nameAr : alarm.nameEn,
                      style: TextStyle(
                        color: fg,
                        fontWeight: s.customAlarmPath.isEmpty && s.alarmSoundId == alarm.id
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.play_circle_outline_rounded, color: accent),
                      onPressed: () async {
                        await c.clearCustomAlarm();
                        await c.updateSettings((st) => st.copyWith(alarmSoundId: alarm.id));
                        c.audioEngine.playAlarm(alarm.id, s.alarmVolume);
                      },
                    ),
                    onTap: () async {
                      await c.clearCustomAlarm();
                      await c.updateSettings((st) => st.copyWith(alarmSoundId: alarm.id));
                      c.audioEngine.playAlarm(alarm.id, s.alarmVolume);
                    },
                  ),
                const Divider(),
                Row(
                  children: [
                    Icon(Icons.volume_down_rounded, color: fg.withValues(alpha: 0.7)),
                    Expanded(
                      child: Slider(
                        value: s.alarmVolume,
                        activeColor: accent,
                        onChanged: (v) =>
                            c.updateSettings((st) => st.copyWith(alarmVolume: v)),
                      ),
                    ),
                    Text(
                      '${(s.alarmVolume * 100).round()}%',
                      style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.7)),
                    ),
                  ],
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    isAr ? 'صوت تكة الثواني' : 'Second Tick Sound',
                    style: TextStyle(fontSize: 13.5, color: fg),
                  ),
                  value: s.tickSoundEnabled,
                  activeThumbColor: accent,
                  onChanged: (v) =>
                      c.updateSettings((st) => st.copyWith(tickSoundEnabled: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    isAr ? 'تنبيه ناعم في منتصف الجلسة' : 'Halfway Gentle Chime',
                    style: TextStyle(fontSize: 13.5, color: fg),
                  ),
                  value: s.halfwayChimeEnabled,
                  activeThumbColor: accent,
                  onChanged: (v) =>
                      c.updateSettings((st) => st.copyWith(halfwayChimeEnabled: v)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openAddAudioUrlDialog(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr,
  ) {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
        title: Text(isAr ? 'إضافة رابط مقطع صوتي' : 'Add Audio URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                hintText: isAr ? 'اسم المقطع (مثال: موسيقى هادئة)' : 'Track title',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: urlCtrl,
              decoration: InputDecoration(
                hintText: 'https://.../audio.mp3',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await c.addCustomAudioUrl(titleCtrl.text, urlCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(isAr ? 'إضافة' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _openSaveMixDialog(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr,
  ) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
        title: Text(isAr ? 'حفظ المزيج الصوتي' : 'Save Sound Mix'),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: isAr ? 'مثال: تركيز ليلي هادئ' : 'e.g. Late Night Flow',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                c.saveCurrentAsSoundPreset(name);
              }
              Navigator.pop(ctx);
            },
            child: Text(isAr ? 'حفظ' : 'Save'),
          ),
        ],
      ),
    );
  }
}
