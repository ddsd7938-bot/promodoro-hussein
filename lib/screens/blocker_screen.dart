import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';
import '../widgets/background_layer.dart';
import '../widgets/glass_card.dart';

class AppBlockerScreen extends StatefulWidget {
  final AppController controller;

  const AppBlockerScreen({super.key, required this.controller});

  @override
  State<AppBlockerScreen> createState() => _AppBlockerScreenState();
}

class _AppBlockerScreenState extends State<AppBlockerScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  static const List<String> _socialKeywords = [
    'instagram',
    'tiktok',
    'musically',
    'youtube',
    'facebook',
    'katana',
    'snapchat',
    'twitter',
    'telegram',
    'whatsapp',
    'reddit',
    'discord',
    'twitch',
    'netflix',
    'pubg',
    'freefire',
    'roblox',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.refreshBlockerStatus();
      widget.controller.loadInstalledApps();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.refreshBlockerStatus();
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final s = c.settings;
        final isAr = s.languageCode == 'ar';
        final isDark = s.darkMode;
        final fg = isDark ? Colors.white : const Color(0xFF0F172A);
        final accent = Color(s.accentColorValue);
        final supportsAndroidLock = c.platformInfo.supportsAppLock;

        final filteredApps = c.installedApps.where((app) {
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return app.appName.toLowerCase().contains(q) ||
              app.packageName.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF08090F) : const Color(0xFFF3F6FC),
          body: AppBackgroundLayer(
            controller: c,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    children: [
                      // Top Bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(Icons.arrow_back_rounded, color: fg),
                              style: IconButton.styleFrom(
                                backgroundColor: fg.withValues(alpha: 0.1),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAr ? 'قفل التطبيقات أثناء الدراسة' : 'Focus App Blocker',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18.5,
                                      fontWeight: FontWeight.w800,
                                      color: fg,
                                    ),
                                  ),
                                  Text(
                                    isAr
                                        ? 'يُرفع القفل تلقائياً فور انتهاء المؤقت'
                                        : 'Automatically unlocks as soon as focus ends',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: fg.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.isAppLockCurrentlyActive
                                    ? const Color(0xFF10F5B4).withValues(alpha: 0.2)
                                    : fg.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: c.isAppLockCurrentlyActive
                                      ? const Color(0xFF10F5B4)
                                      : fg.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Text(
                                c.isAppLockCurrentlyActive
                                    ? (isAr ? '🔒 مقفل الآن' : '🔒 Locked')
                                    : (s.appLockEnabled
                                        ? (isAr ? 'مجهّز' : 'Armed')
                                        : (isAr ? 'متوقف' : 'Off')),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: c.isAppLockCurrentlyActive
                                      ? const Color(0xFF10F5B4)
                                      : fg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          children: [
                            // Platform / Accessibility Status Banner
                            if (supportsAndroidLock)
                              GlassCard(
                                isDark: isDark,
                                opacity: s.glassOpacity,
                                borderColor: c.accessibilityEnabled
                                    ? const Color(0xFF10F5B4).withValues(alpha: 0.55)
                                    : Colors.amber.withValues(alpha: 0.65),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          c.accessibilityEnabled
                                              ? Icons.verified_user_rounded
                                              : Icons.admin_panel_settings_rounded,
                                          color: c.accessibilityEnabled
                                              ? const Color(0xFF10F5B4)
                                              : Colors.amber,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            c.accessibilityEnabled
                                                ? (isAr
                                                    ? 'خدمة حظر التطبيقات مفعّلة وجاهزة ✓'
                                                    : 'App Blocker Service is active ✓')
                                                : (isAr
                                                    ? 'تفعيل إذن قفل التطبيقات (مرة واحدة)'
                                                    : 'Enable App Blocker Permission (One-Time)'),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: fg,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      c.accessibilityEnabled
                                          ? (isAr
                                              ? 'تم صد ${c.blockedAttemptsCount} محاولة تشتت حتى الآن. أي تطبيق تحدده بالأسفل سيُقفل طوال جلسة الدراسة ويُفتح تلقائياً عند انتهاء الوقت.'
                                              : 'Blocked ${c.blockedAttemptsCount} distractions so far. Selected apps lock during focus and unlock automatically when time ends.')
                                          : (isAr
                                              ? 'افتح إعدادات «إمكانية الوصول» ثم فعّل «قفل التطبيقات — برومودورو» ليتمكن التطبيق من حجب التطبيقات المشتتة أثناء الدراسة.'
                                              : 'Open Accessibility Settings and turn on "قفل التطبيقات — برومودورو" to lock selected apps during focus.'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: fg.withValues(alpha: 0.72),
                                        height: 1.45,
                                      ),
                                    ),
                                    if (!c.accessibilityEnabled) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton.icon(
                                              onPressed: () =>
                                                  NativeBridge.openAccessibilitySettings(),
                                              icon: const Icon(Icons.settings_accessibility_rounded,
                                                  size: 18),
                                              label: Text(isAr
                                                  ? 'تفعيل الإذن من الإعدادات'
                                                  : 'Open Accessibility Settings'),
                                              style: FilledButton.styleFrom(
                                                backgroundColor: accent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton.filledTonal(
                                            tooltip: isAr ? 'تحديث الحالة' : 'Refresh',
                                            onPressed: c.refreshBlockerStatus,
                                            icon: const Icon(Icons.refresh_rounded),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              )
                            else
                              GlassCard(
                                isDark: isDark,
                                opacity: s.glassOpacity,
                                borderColor: accent.withValues(alpha: 0.45),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.info_outline_rounded, color: accent),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            isAr
                                                ? 'قفل التطبيقات التلقائي على أندرويد ووضع الصرامة للآيفون'
                                                : 'Native App Lock on Android & Focus Shield on iOS',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: fg,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      isAr
                                          ? 'ميزة قفل التطبيقات الأخرى تلقائياً تعمل بالكامل على نظام أندرويد عبر ملف APK. أما على الآيفون (iOS) فيمنع النظام قفل التطبيقات الأخرى برمجياً إلا بشهادة مطوّر Apple Family Controls، ويمكنك تفعيل «وضع التركيز الصارم» هنا لتنبيهك فوراً عند الخروج أو استخدام «الحد من التطبيقات» في إعدادات مدة استخدام الجهاز بالآيفون.'
                                          : 'Full OS cross-app locking runs natively on Android. On iOS, Apple restricts locking third-party apps without an approved Family Controls entitlement; enable Strict Focus Mode here or iOS Screen Time App Limits.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: fg.withValues(alpha: 0.74),
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            const SizedBox(height: 12),

                            // Lock Rules Switches
                            GlassCard(
                              isDark: isDark,
                              opacity: s.glassOpacity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              child: Column(
                                children: [
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      isAr
                                          ? 'قفل التطبيقات تلقائياً أثناء جلسة الدراسة'
                                          : 'Auto-lock selected apps during focus',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: fg,
                                      ),
                                    ),
                                    subtitle: Text(
                                      isAr
                                          ? 'يُفعّل عند بدء مؤقت التركيز ويُفتح تلقائياً عند الانتهاء'
                                          : 'Locks when focus starts & unlocks at 00:00',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: fg.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    value: s.appLockEnabled,
                                    activeThumbColor: accent,
                                    onChanged: (v) {
                                      if (!v &&
                                          c.isAppLockCurrentlyActive &&
                                          s.appLockHardMode) {
                                        _snack(isAr
                                            ? 'القفل الصارم مفعّل! انتظر انتهاء الجلسة أولاً'
                                            : 'Hard Lock active until timer finishes!');
                                        return;
                                      }
                                      c.updateSettings((st) => st.copyWith(appLockEnabled: v));
                                    },
                                  ),
                                  const Divider(height: 4),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      isAr
                                          ? 'القفل الصارم (يمنع إلغاء القفل حتى انتهاء الوقت)'
                                          : 'Hard Lock (cannot unlock early)',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: fg,
                                      ),
                                    ),
                                    subtitle: Text(
                                      isAr
                                          ? 'يحمي عزيمتك ويمنع تعديل القائمة أثناء التركيز'
                                          : 'Prevents changing blocked apps while timer runs',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: fg.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    value: s.appLockHardMode,
                                    activeThumbColor: accent,
                                    onChanged: (v) {
                                      if (!v && c.isAppLockCurrentlyActive) {
                                        _snack(isAr
                                            ? 'لا يمكن إيقاف القفل الصارم أثناء جلسة نشطة'
                                            : 'Cannot disable Hard Lock during active focus');
                                        return;
                                      }
                                      c.updateSettings((st) => st.copyWith(appLockHardMode: v));
                                    },
                                  ),
                                ],
                              ),
                            ),

                            if (supportsAndroidLock) ...[
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    isAr
                                        ? 'اختر التطبيقات المراد قفلها (${s.lockedAppPackages.length})'
                                        : 'Select Apps to Lock (${s.lockedAppPackages.length})',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: fg,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: isAr ? 'تحديث القائمة' : 'Reload Apps',
                                    onPressed: () => c.loadInstalledApps(force: true),
                                    icon: Icon(Icons.refresh_rounded, color: accent),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Search & Quick Social Select
                              TextField(
                                controller: _searchCtrl,
                                style: TextStyle(color: fg, fontSize: 13.5),
                                onChanged: (v) => setState(() => _query = v.trim()),
                                decoration: InputDecoration(
                                  prefixIcon: Icon(Icons.search_rounded,
                                      color: fg.withValues(alpha: 0.5)),
                                  hintText: isAr
                                      ? 'ابحث باسم التطبيق (انستغرام، تيك توك...)'
                                      : 'Search installed apps...',
                                  hintStyle: TextStyle(color: fg.withValues(alpha: 0.45)),
                                  filled: true,
                                  fillColor: fg.withValues(alpha: 0.08),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  ActionChip(
                                    avatar: Icon(Icons.bolt_rounded, size: 16, color: accent),
                                    label: Text(
                                      isAr
                                          ? 'تحديد تطبيقات التواصل والترفيه'
                                          : 'Select Social & Video Apps',
                                      style: TextStyle(fontSize: 12, color: fg),
                                    ),
                                    backgroundColor: accent.withValues(alpha: 0.14),
                                    side: BorderSide(color: accent.withValues(alpha: 0.4)),
                                    onPressed: () async {
                                      if (c.isAppLockCurrentlyActive && s.appLockHardMode) {
                                        _snack(isAr
                                            ? 'القفل الصارم يمنع التعديل أثناء الجلسة'
                                            : 'Hard Lock prevents edits during session');
                                        return;
                                      }
                                      final matched = c.installedApps
                                          .where((a) => _socialKeywords.any((kw) =>
                                              a.packageName.toLowerCase().contains(kw) ||
                                              a.appName.toLowerCase().contains(kw)))
                                          .map((a) => a.packageName)
                                          .toSet();
                                      final next = {...s.lockedAppPackages, ...matched}.toList();
                                      await c.updateSettings(
                                          (st) => st.copyWith(lockedAppPackages: next));
                                      _snack(isAr
                                          ? 'تم تحديد ${matched.length} تطبيق شائع'
                                          : 'Selected ${matched.length} social apps');
                                    },
                                  ),
                                  if (s.lockedAppPackages.isNotEmpty)
                                    ActionChip(
                                      label: Text(
                                        isAr ? 'إلغاء الكل' : 'Clear All',
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.redAccent),
                                      ),
                                      backgroundColor: fg.withValues(alpha: 0.08),
                                      side: BorderSide.none,
                                      onPressed: () {
                                        if (c.isAppLockCurrentlyActive && s.appLockHardMode) {
                                          _snack(isAr
                                              ? 'القفل الصارم مفعّل حتى انتهاء الوقت'
                                              : 'Hard Lock active until timer ends');
                                          return;
                                        }
                                        c.updateSettings(
                                            (st) => st.copyWith(lockedAppPackages: []));
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              if (c.loadingInstalledApps)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 32),
                                  child: Center(child: CircularProgressIndicator()),
                                )
                              else if (filteredApps.isEmpty)
                                GlassCard(
                                  isDark: isDark,
                                  opacity: s.glassOpacity,
                                  child: Text(
                                    isAr
                                        ? 'لم يتم العثور على تطبيقات مطابقة'
                                        : 'No matching apps found',
                                    style: TextStyle(color: fg.withValues(alpha: 0.65)),
                                  ),
                                )
                              else
                                GlassCard(
                                  isDark: isDark,
                                  opacity: s.glassOpacity,
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Column(
                                    children: [
                                      for (final app in filteredApps)
                                        CheckboxListTile(
                                          value: s.lockedAppPackages
                                              .contains(app.packageName),
                                          activeColor: accent,
                                          secondary: app.iconBytes != null &&
                                                  app.iconBytes!.isNotEmpty
                                              ? ClipRRect(
                                                  borderRadius: BorderRadius.circular(10),
                                                  child: Image.memory(
                                                    Uint8List.fromList(app.iconBytes!),
                                                    width: 38,
                                                    height: 38,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Icon(Icons.apps_rounded, color: fg),
                                          title: Text(
                                            app.appName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: fg,
                                            ),
                                          ),
                                          subtitle: Text(
                                            app.packageName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: fg.withValues(alpha: 0.48),
                                            ),
                                          ),
                                          onChanged: (_) async {
                                            final ok = await c
                                                .toggleLockedPackage(app.packageName);
                                            if (!ok) {
                                              _snack(isAr
                                                  ? 'القفل الصارم يمنع تعديل التطبيقات أثناء التركيز'
                                                  : 'Hard Lock prevents unlocking during focus');
                                            }
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
