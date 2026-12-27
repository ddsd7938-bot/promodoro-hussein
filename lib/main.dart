import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_strings.dart';
import 'screens/sounds_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/studio_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/timer_screen.dart';
import 'state/app_controller.dart';
import 'widgets/background_layer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PromodoroHusseinApp());
}

class PromodoroHusseinApp extends StatefulWidget {
  const PromodoroHusseinApp({super.key});

  @override
  State<PromodoroHusseinApp> createState() => _PromodoroHusseinAppState();
}

class _PromodoroHusseinAppState extends State<PromodoroHusseinApp> {
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final s = _controller.settings;
        final isAr = s.languageCode == 'ar';
        final accent = Color(s.accentColorValue);
        final brightness = s.darkMode ? Brightness.dark : Brightness.light;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: isAr ? 'برومودورو — حسين علي' : 'Promodoro — Hussein Ali',
          locale: Locale(s.languageCode),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            brightness: brightness,
            fontFamily: 'Tajawal',
            colorScheme: ColorScheme.fromSeed(
              seedColor: accent,
              brightness: brightness,
            ),
            scaffoldBackgroundColor: Colors.transparent,
          ),
          home: MainShell(controller: _controller),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final AppController controller;

  const MainShell({super.key, required this.controller});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  bool _jumpToBg = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.settings;
    final isAr = s.languageCode == 'ar';
    final l = AppStrings(isAr);
    final isDark = s.darkMode;
    final accent = Color(s.accentColorValue);

    if (!c.isLoaded) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0B10),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: accent),
              const SizedBox(height: 14),
              const Text(
                'برومودورو — حسين علي',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final screens = [
      TimerScreen(
        controller: c,
        onOpenStudioBackground: () {
          setState(() {
            _jumpToBg = true;
            _tabIndex = 4;
          });
        },
        onOpenSounds: () {
          setState(() {
            _jumpToBg = false;
            _tabIndex = 2;
          });
        },
      ),
      TasksScreen(
        controller: c,
        onFocusTaskStarted: () => setState(() => _tabIndex = 0),
      ),
      SoundsScreen(controller: c),
      StatsScreen(controller: c),
      StudioScreen(
        controller: c,
        focusBackgroundOnOpen: _jumpToBg,
      ),
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF08090F) : const Color(0xFFF3F6FC),
      body: AppBackgroundLayer(
        controller: c,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: IndexedStack(
                  index: _tabIndex,
                  children: screens,
                ),
              ),
            ),

            // Floating Glass Bottom Nav Bar
            if (!c.zenMode)
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0E111B).withValues(alpha: 0.96)
                              : Colors.white.withValues(alpha: 0.97),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.16)
                                : Colors.black.withValues(alpha: 0.08),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.48),
                              blurRadius: 26,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _NavItem(
                              icon: Icons.timer_rounded,
                              label: l.navTimer,
                              selected: _tabIndex == 0,
                              accent: accent,
                              isDark: isDark,
                              onTap: () => setState(() {
                                _jumpToBg = false;
                                _tabIndex = 0;
                              }),
                            ),
                            _NavItem(
                              icon: Icons.task_alt_rounded,
                              label: l.navTasks,
                              selected: _tabIndex == 1,
                              accent: accent,
                              isDark: isDark,
                              onTap: () => setState(() {
                                _jumpToBg = false;
                                _tabIndex = 1;
                              }),
                            ),
                            _NavItem(
                              icon: Icons.graphic_eq_rounded,
                              label: l.navSounds,
                              selected: _tabIndex == 2,
                              accent: accent,
                              isDark: isDark,
                              onTap: () => setState(() {
                                _jumpToBg = false;
                                _tabIndex = 2;
                              }),
                            ),
                            _NavItem(
                              icon: Icons.insights_rounded,
                              label: l.navStats,
                              selected: _tabIndex == 3,
                              accent: accent,
                              isDark: isDark,
                              onTap: () => setState(() {
                                _jumpToBg = false;
                                _tabIndex = 3;
                              }),
                            ),
                            _NavItem(
                              icon: Icons.palette_rounded,
                              label: l.navStudio,
                              selected: _tabIndex == 4,
                              accent: accent,
                              isDark: isDark,
                              onTap: () => setState(() {
                                _jumpToBg = false;
                                _tabIndex = 4;
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 21,
              color: selected ? accent : fg.withValues(alpha: 0.58),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
