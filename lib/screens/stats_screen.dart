import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';
import '../widgets/glass_card.dart';

class StatsScreen extends StatelessWidget {
  final AppController controller;

  const StatsScreen({super.key, required this.controller});

  String _fmtDuration(int mins, bool isAr) {
    if (mins < 60) return '$mins ${isAr ? "د" : "m"}';
    final h = mins ~/ 60;
    final m = mins % 60;
    if (m == 0) return '$h ${isAr ? "س" : "h"}';
    return '$h${isAr ? "س" : "h"} $m${isAr ? "د" : "m"}';
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.settings;
    final isAr = s.languageCode == 'ar';
    final isDark = s.darkMode;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(s.accentColorValue);

    final weekData = c.last7DaysFocusMinutes();
    final heatMap = c.heatmapDays(count: 70);
    final catMap = c.categoryMinutesBreakdown();
    final todBuckets = c.timeOfDayMinutes();
    final badges = c.computeBadges();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isAr ? 'الإحصائيات والإنجازات' : 'Analytics & Mastery',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: fg),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: isAr ? 'إضافة جلسة يدوياً' : 'Log Manual Session',
                onPressed: () => _openManualSessionDialog(context, c, isDark, isAr),
                icon: Icon(Icons.add_circle_outline_rounded, color: accent),
                style: IconButton.styleFrom(backgroundColor: fg.withValues(alpha: 0.08)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // XP Level & Rank Card
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            borderColor: accent.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [accent, Color.lerp(accent, Colors.amber, 0.4)!],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${c.focusLevel}',
                        style: const TextStyle(
                          fontFamily: 'IBMPlexMono',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.ownerName} • ${c.levelRankName(isAr)}',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: fg,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${c.xpPoints} XP • ${isAr ? "المستوى" : "Level"} ${c.focusLevel}',
                            style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.65)),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '🔥 ${c.currentStreakDays} ${isAr ? "يوم" : "d"}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.amber.shade400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: c.levelProgress,
                    minHeight: 7,
                    backgroundColor: fg.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 4 KPI Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.75,
            children: [
              _KpiTile(
                title: isAr ? 'تركيز اليوم' : 'Today Focus',
                value: _fmtDuration(c.todayFocusMinutes, isAr),
                icon: Icons.today_rounded,
                color: accent,
                fg: fg,
                isDark: isDark,
                glassOpacity: s.glassOpacity,
              ),
              _KpiTile(
                title: isAr ? 'جلسات اليوم' : 'Today Sessions',
                value: '${c.todayFocusSessionsCount} 🍅',
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF10F5B4),
                fg: fg,
                isDark: isDark,
                glassOpacity: s.glassOpacity,
              ),
              _KpiTile(
                title: isAr ? 'أطول سلسلة' : 'Best Streak',
                value: '${c.bestStreakDays} ${isAr ? "أيام" : "days"}',
                icon: Icons.local_fire_department_rounded,
                color: const Color(0xFFFB923C),
                fg: fg,
                isDark: isDark,
                glassOpacity: s.glassOpacity,
              ),
              _KpiTile(
                title: isAr ? 'الإجمالي الكلي' : 'All-Time Total',
                value: _fmtDuration(c.totalFocusMinutes, isAr),
                icon: Icons.all_inclusive_rounded,
                color: const Color(0xFF38BDF8),
                fg: fg,
                isDark: isDark,
                glassOpacity: s.glassOpacity,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Last 7 Days Bar Chart
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'نشاط آخر 7 أيام (بالدقائق)' : 'Last 7 Days (Minutes)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: fg),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 145,
                  child: _WeeklyBarChart(
                    data: weekData,
                    accent: accent,
                    fg: fg,
                    isAr: isAr,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 10-Week Activity Heatmap
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isAr ? 'خريطة الالتزام (10 أسابيع)' : '10-Week Activity Heatmap',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: fg),
                    ),
                    Text(
                      '${c.totalFocusSessionsCount} ${isAr ? "جلسة" : "sessions"}',
                      style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ActivityHeatmap(map: heatMap, accent: accent, fg: fg),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Category Breakdown Donut + Time of Day
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'توزيع التركيز حسب التصنيف' : 'Focus by Category',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: fg),
                ),
                const SizedBox(height: 14),
                if (catMap.isEmpty)
                  Text(
                    isAr
                        ? 'أكمل جلسة واحدة ليظهر الرسم البياني هنا'
                        : 'Complete a session to view category breakdown',
                    style: TextStyle(fontSize: 12.5, color: fg.withValues(alpha: 0.6)),
                  )
                else
                  Row(
                    children: [
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: CustomPaint(
                          painter: _DonutChartPainter(
                            catMap: catMap,
                            total: c.totalFocusMinutes,
                            fg: fg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            for (final e in catMap.entries)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: TaskCategory.byId(e.key).color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isAr
                                            ? TaskCategory.byId(e.key).nameAr
                                            : TaskCategory.byId(e.key).nameEn,
                                        style: TextStyle(fontSize: 12.5, color: fg),
                                      ),
                                    ),
                                    Text(
                                      _fmtDuration(e.value, isAr),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: fg.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 18),
                Text(
                  isAr ? 'ذروة إنتاجيتك خلال اليوم' : 'Peak Productivity Hours',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: fg),
                ),
                const SizedBox(height: 10),
                _TimeOfDayBars(buckets: todBuckets, accent: accent, fg: fg, isAr: isAr),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Achievement Badges
          Text(
            isAr ? 'أوسمة الإنجاز' : 'Achievement Badges',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.55,
            ),
            itemBuilder: (_, idx) {
              final b = badges[idx];
              return GlassCard(
                isDark: isDark,
                opacity: s.glassOpacity,
                borderColor: b.unlocked ? b.color.withValues(alpha: 0.65) : null,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          b.icon,
                          color: b.unlocked ? b.color : fg.withValues(alpha: 0.25),
                          size: 24,
                        ),
                        Icon(
                          b.unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                          size: 16,
                          color: b.unlocked ? b.color : fg.withValues(alpha: 0.3),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      isAr ? b.titleAr : b.titleEn,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: b.unlocked ? fg : fg.withValues(alpha: 0.45),
                      ),
                    ),
                    Text(
                      isAr ? b.descAr : b.descEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: fg.withValues(alpha: b.unlocked ? 0.68 : 0.35),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Recent History + Demo / Clear actions
          Row(
            children: [
              Expanded(
                child: Text(
                  isAr ? 'سجل الجلسات الأخيرة' : 'Recent Sessions',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg),
                ),
              ),
              if (c.sessions.isEmpty)
                TextButton(
                  onPressed: c.loadDemoAnalyticsData,
                  child: Text(isAr ? 'معاينة بيانات تجريبية' : 'Load Demo'),
                )
              else
                TextButton(
                  onPressed: c.clearSessionsOnly,
                  child: Text(
                    isAr ? 'تصفير السجل' : 'Clear',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
            ],
          ),
          if (c.sessions.isEmpty)
            GlassCard(
              isDark: isDark,
              opacity: s.glassOpacity,
              child: Text(
                isAr
                    ? 'لم تسجل جلسات بعد. ابدأ أول جلسة تركيز أو أضف جلسة يدوياً!'
                    : 'No sessions recorded yet. Start focusing or log a session manually!',
                style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.65)),
              ),
            )
          else
            for (final rec in c.sessions.take(12)) ...[
              const SizedBox(height: 8),
              GlassCard(
                isDark: isDark,
                opacity: s.glassOpacity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      TaskCategory.byId(rec.categoryId).icon,
                      color: TaskCategory.byId(rec.categoryId).color,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rec.taskTitle?.isNotEmpty == true
                                ? rec.taskTitle!
                                : (rec.phase == TimerPhase.focus
                                    ? (isAr ? 'جلسة تركيز' : 'Focus Session')
                                    : (isAr ? 'استراحة' : 'Break')),
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
                          ),
                          if (rec.note.isNotEmpty)
                            Text(
                              rec.note,
                              style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.6)),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      '${(rec.durationSeconds / 60).round()} ${isAr ? "د" : "m"}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accent),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }

  void _openManualSessionDialog(
    BuildContext context,
    AppController c,
    bool isDark,
    bool isAr,
  ) {
    final titleCtrl = TextEditingController();
    int mins = 25;
    String cat = 'study';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF121622) : Colors.white,
          title: Text(isAr ? 'تسجيل جلسة يدوياً' : 'Log Focus Session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  hintText: isAr ? 'عنوان الجلسة (اختياري)' : 'Session title (optional)',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isAr ? 'المدة' : 'Duration'),
                  DropdownButton<int>(
                    value: mins,
                    items: [15, 25, 45, 50, 60, 90]
                        .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                        .toList(),
                    onChanged: (v) => setModalState(() => mins = v ?? 25),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isAr ? 'التصنيف' : 'Category'),
                  DropdownButton<String>(
                    value: cat,
                    items: TaskCategory.all
                        .map((e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(isAr ? e.nameAr : e.nameEn),
                            ))
                        .toList(),
                    onChanged: (v) => setModalState(() => cat = v ?? 'study'),
                  ),
                ],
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
                await c.addManualSession(
                  minutes: mins,
                  categoryId: cat,
                  taskTitle: titleCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(isAr ? 'إضافة' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color fg;
  final bool isDark;
  final double glassOpacity;

  const _KpiTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.fg,
    required this.isDark,
    required this.glassOpacity,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      isDark: isDark,
      opacity: glassOpacity,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.65))),
              Icon(icon, size: 18, color: color),
            ],
          ),
          Text(
            value,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: fg),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final List<MapEntry<DateTime, int>> data;
  final Color accent;
  final Color fg;
  final bool isAr;

  const _WeeklyBarChart({
    required this.data,
    required this.accent,
    required this.fg,
    required this.isAr,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = max(30, data.fold<int>(0, (m, e) => max(m, e.value)));
    const arDays = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
    const enDays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final entry in data)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (entry.value > 0)
                  Text(
                    '${entry.value}',
                    style: TextStyle(fontSize: 10, color: fg.withValues(alpha: 0.7)),
                  ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 18,
                  height: max(6.0, (entry.value / maxVal) * 95),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        accent.withValues(alpha: entry.value > 0 ? 0.55 : 0.12),
                        accent.withValues(alpha: entry.value > 0 ? 1.0 : 0.18),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isAr
                      ? arDays[entry.key.weekday - 1]
                      : enDays[entry.key.weekday - 1],
                  style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.65)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ActivityHeatmap extends StatelessWidget {
  final Map<DateTime, int> map;
  final Color accent;
  final Color fg;

  const _ActivityHeatmap({
    required this.map,
    required this.accent,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final entries = map.entries.toList();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final e in entries)
          Tooltip(
            message: '${e.key.month}/${e.key.day}: ${e.value} min',
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: e.value == 0
                    ? fg.withValues(alpha: 0.08)
                    : accent.withValues(
                        alpha: e.value < 30
                            ? 0.35
                            : (e.value < 75 ? 0.65 : 0.98),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final Map<String, int> catMap;
  final int total;
  final Color fg;

  _DonutChartPainter({
    required this.catMap,
    required this.total,
    required this.fg,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final rect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    double start = -pi / 2;
    for (final e in catMap.entries) {
      final sweep = (e.value / total) * 2 * pi;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = TaskCategory.byId(e.key).color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.butt,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.total != total;
}

class _TimeOfDayBars extends StatelessWidget {
  final List<int> buckets;
  final Color accent;
  final Color fg;
  final bool isAr;

  const _TimeOfDayBars({
    required this.buckets,
    required this.accent,
    required this.fg,
    required this.isAr,
  });

  @override
  Widget build(BuildContext context) {
    final labels = isAr
        ? ['صباحاً', 'ظهراً', 'مساءً', 'ليلاً']
        : ['Morning', 'Afternoon', 'Evening', 'Night'];
    final maxVal = max(1, buckets.reduce(max));
    return Row(
      children: [
        for (int i = 0; i < 4; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(labels[i], style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.68))),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: buckets[i] / maxVal,
                      minHeight: 6,
                      backgroundColor: fg.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation(accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
