import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_models.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';
import '../widgets/background_layer.dart';
import '../widgets/brand_icon_widget.dart';
import '../widgets/glass_card.dart';
import 'blocker_screen.dart';

class StudioScreen extends StatefulWidget {
  final AppController controller;
  final bool focusBackgroundOnOpen;

  const StudioScreen({
    super.key,
    required this.controller,
    this.focusBackgroundOnOpen = false,
  });

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  final ScrollController _scrollCtrl = ScrollController();
  final GlobalKey _bgSectionKey = GlobalKey();
  late final TextEditingController _bgUrlCtrl;
  late final TextEditingController _iconUrlCtrl;
  late final TextEditingController _shortcutLabelCtrl;
  late final TextEditingController _ownerCtrl;

  static const List<Color> _accentChoices = [
    Color(0xFFFF485A),
    Color(0xFFF6C95F),
    Color(0xFF10F5B4),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
    Color(0xFFF472B6),
    Color(0xFF60A5FA),
    Color(0xFF34D399),
    Color(0xFFE2E8F0),
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    _bgUrlCtrl = TextEditingController(text: s.backgroundUrl);
    _iconUrlCtrl = TextEditingController(text: s.customIconUrl);
    _shortcutLabelCtrl = TextEditingController(text: s.customShortcutLabel);
    _ownerCtrl = TextEditingController(text: s.ownerName);

    if (widget.focusBackgroundOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollToBackground());
    }
  }

  @override
  void didUpdateWidget(covariant StudioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusBackgroundOnOpen && !oldWidget.focusBackgroundOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => scrollToBackground());
    }
  }

  void scrollToBackground() {
    final ctx = _bgSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _bgUrlCtrl.dispose();
    _iconUrlCtrl.dispose();
    _shortcutLabelCtrl.dispose();
    _ownerCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.settings;
    final isAr = s.languageCode == 'ar';
    final isDark = s.darkMode;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    final accent = Color(s.accentColorValue);

    return SafeArea(
      bottom: false,
      child: ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 125),
        children: [
          Text(
            isAr ? 'استوديو التخصيص والإعدادات' : 'Customization & Settings',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: fg),
          ),
          const SizedBox(height: 4),
          Text(
            isAr
                ? 'تحكم كامل بأيقونة التطبيق الخارجية، خلفية الشاشة، والمؤقت'
                : 'Customize the launcher icon, timer wallpaper, theme & behavior',
            style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.65)),
          ),

          const SizedBox(height: 16),

          // =========================================================
          // SECTION 1: EXTERNAL APP ICON STUDIO
          // =========================================================
          _SectionTitle(
            icon: Icons.apps_rounded,
            title: isAr ? 'أيقونة التطبيق الخارجية' : 'External App Icon Studio',
            accent: accent,
            fg: fg,
          ),
          const SizedBox(height: 8),

          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Simulated Phone Home Screen Preview
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF141B2D).withValues(alpha: 0.85),
                        const Color(0xFF0B0E17).withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        isAr ? 'معاينة الأيقونة على شاشة الهاتف' : 'Home Screen Preview',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _MockPhoneTile(icon: Icons.calendar_today_rounded, label: isAr ? 'التقويم' : 'Calendar'),
                          Column(
                            children: [
                              BrandIconWidget(controller: c, size: 62),
                              const SizedBox(height: 6),
                              Text(
                                s.customShortcutLabel.isEmpty ? 'برومودورو' : s.customShortcutLabel,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          _MockPhoneTile(icon: Icons.music_note_rounded, label: isAr ? 'الموسيقى' : 'Music'),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                Text(
                  isAr ? '1) اختر من الأيقونات الاحترافية المدمجة (أندرويد وآيفون)' : '1) Built-in Native Launcher Icons',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: AppIconVariant.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (_, idx) {
                    final v = AppIconVariant.all[idx];
                    final selected = s.selectedIconId == v.id &&
                        s.customIconPhotoPath.isEmpty &&
                        s.customIconWebDataUrl.isEmpty &&
                        s.customIconUrl.isEmpty;

                    return GestureDetector(
                      onTap: () async {
                        final ok = await c.applyBundledAppIcon(v.id);
                        _snack(
                          ok
                              ? (isAr
                                  ? 'تم تغيير أيقونة التطبيق إلى: ${v.nameAr}'
                                  : 'App icon updated to ${v.nameEn}')
                              : (isAr
                                  ? 'تم حفظ اختيار الأيقونة: ${v.nameAr}'
                                  : 'Icon style saved: ${v.nameEn}'),
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected ? v.previewAccent : Colors.transparent,
                                width: 2.2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                v.assetPath,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isAr ? v.nameAr : v.nameEn,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.15,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                              color: selected ? v.previewAccent : fg.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const Divider(height: 24),
                Text(
                  isAr ? '2) ضع أي صورة من بالك على الأيقونة' : '2) Use Any Custom Photo on Icon',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 8),

                // Shape & Label
                Row(
                  children: [
                    _ShapeChip(
                      label: isAr ? 'منحني' : 'Squircle',
                      selected: s.customIconShape == 'squircle',
                      accent: accent,
                      fg: fg,
                      onTap: () => c.updateSettings((st) => st.copyWith(customIconShape: 'squircle')),
                    ),
                    const SizedBox(width: 6),
                    _ShapeChip(
                      label: isAr ? 'دائري' : 'Circle',
                      selected: s.customIconShape == 'circle',
                      accent: accent,
                      fg: fg,
                      onTap: () => c.updateSettings((st) => st.copyWith(customIconShape: 'circle')),
                    ),
                    const SizedBox(width: 6),
                    _ShapeChip(
                      label: isAr ? 'مربع' : 'Square',
                      selected: s.customIconShape == 'square',
                      accent: accent,
                      fg: fg,
                      onTap: () => c.updateSettings((st) => st.copyWith(customIconShape: 'square')),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await c.pickCustomIconFromGallery();
                          if (ok) {
                            _snack(isAr ? 'تم اختيار صورتك للأيقونة!' : 'Custom icon photo selected!');
                          }
                        },
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: Text(isAr ? 'صورة من الجهاز' : 'Pick Photo'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _shortcutLabelCtrl,
                        style: TextStyle(color: fg, fontSize: 13),
                        onChanged: (v) =>
                            c.updateSettings((st) => st.copyWith(customShortcutLabel: v)),
                        decoration: InputDecoration(
                          labelText: isAr ? 'اسم الأيقونة' : 'Icon Label',
                          filled: true,
                          fillColor: fg.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _iconUrlCtrl,
                        style: TextStyle(color: fg, fontSize: 12.5),
                        decoration: InputDecoration(
                          hintText: isAr ? 'رابط صورة للأيقونة (URL)...' : 'Image URL for icon...',
                          hintStyle: TextStyle(color: fg.withValues(alpha: 0.45)),
                          filled: true,
                          fillColor: fg.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        c.updateSettings((st) => st.copyWith(
                              customIconUrl: _iconUrlCtrl.text.trim(),
                              customIconPhotoPath: '',
                              customIconWebDataUrl: '',
                            ));
                        _snack(isAr ? 'تم تطبيق رابط الصورة على الأيقونة' : 'Icon URL applied');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size(56, 44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isAr ? 'تطبيق' : 'Set'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final ok = await c.pinCustomShortcutToHomeScreen();
                      if (ok) {
                        _snack(isAr
                            ? 'تم إرسال الأيقونة بصورتك إلى الشاشة الرئيسية!'
                            : 'Custom icon shortcut sent to Home Screen!');
                      } else {
                        _snack(isAr
                            ? 'على الآيفون أو المتصفح: استخدم زر المشاركة/الاختصارات لإضافة صورتك للشاشة الرئيسية'
                            : 'Use Apple Shortcuts (iOS) or Add to Home Screen (Web) to pin custom photo');
                      }
                    },
                    icon: const Icon(Icons.add_to_home_screen_rounded),
                    label: Text(
                      isAr
                          ? 'تثبيت الأيقونة بصورتك على شاشة الهاتف (أندرويد)'
                          : 'Pin Custom Photo Icon to Home Screen (Android)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    isAr ? 'طريقة وضع أي صورة كأيقونة على شاشة الآيفون (iOS)' : 'How to set any photo on iPhone Home Screen',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: accent),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        isAr
                            ? '1. افتح تطبيق "الاختصارات" (Shortcuts) في الآيفون واضغط (+).\n2. اختر "فتح التطبيق" (Open App) وحدد برومودورو.\n3. اضغط سهم المشاركة ثم "إضافة إلى الشاشة الرئيسية" واختر أي صورة من ألبومك.'
                            : '1. Open Apple Shortcuts and tap (+).\n2. Add "Open App" -> select Promodoro.\n3. Tap Share -> "Add to Home Screen" and pick any photo from Photos.',
                        style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.78), height: 1.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // =========================================================
          // SECTION 2: BACKGROUND & THEME STUDIO
          // =========================================================
          Container(
            key: _bgSectionKey,
            child: _SectionTitle(
              icon: Icons.wallpaper_rounded,
              title: isAr ? 'استوديو الخلفية والمظهر' : 'Background & Visual Studio',
              accent: accent,
              fg: fg,
            ),
          ),
          const SizedBox(height: 8),

          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'خلفيات احترافية مدمجة' : 'Pro Studio Wallpapers',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ProWallpaper.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (_, idx) {
                    final w = ProWallpaper.all[idx];
                    final selected = s.backgroundType == BackgroundType.proWallpaper &&
                        s.backgroundWallpaperId == w.id;
                    return GestureDetector(
                      onTap: () => c.updateSettings((st) => st.copyWith(
                            backgroundType: BackgroundType.proWallpaper,
                            backgroundWallpaperId: w.id,
                            accentColorValue: w.suggestedAccent.toARGB32(),
                          )),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected ? accent : fg.withValues(alpha: 0.16),
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                w.assetPath,
                                fit: BoxFit.cover,
                                cacheWidth: 320,
                              ),
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                                  color: Colors.black.withValues(alpha: 0.62),
                                  child: Text(
                                    isAr ? w.nameAr : w.nameEn,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 10, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),
                Text(
                  isAr ? 'خلفيات متحركة حية (Dynamic)' : 'Live Animated Backgrounds',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final sh in LiveShaderStyle.values)
                      ChoiceChip(
                        label: Text(
                          _shaderName(sh, isAr),
                          style: TextStyle(fontSize: 12, color: fg),
                        ),
                        selected: s.backgroundType == BackgroundType.liveShader &&
                            s.backgroundShaderId == sh,
                        selectedColor: accent.withValues(alpha: 0.28),
                        backgroundColor: fg.withValues(alpha: 0.08),
                        showCheckmark: false,
                        onSelected: (_) => c.updateSettings((st) => st.copyWith(
                              backgroundType: BackgroundType.liveShader,
                              backgroundShaderId: sh,
                            )),
                      ),
                  ],
                ),

                const Divider(height: 24),
                Text(
                  isAr ? 'صورة من الإنترنت أو من جهازك' : 'Internet Image URL or Device Photo',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _bgUrlCtrl,
                        style: TextStyle(color: fg, fontSize: 12.5),
                        decoration: InputDecoration(
                          hintText: isAr
                              ? 'الصق رابط أي صورة من الإنترنت (https://...)'
                              : 'Paste any internet image URL (https://...)',
                          hintStyle: TextStyle(color: fg.withValues(alpha: 0.45)),
                          filled: true,
                          fillColor: fg.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final url = _bgUrlCtrl.text.trim();
                        if (url.isEmpty) return;
                        c.setInternetBackgroundUrl(url);
                        _snack(isAr ? 'تم تعيين صورة الخلفية من الإنترنت!' : 'Internet background applied!');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size(64, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isAr ? 'تطبيق' : 'Apply'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await c.pickBackgroundFromGallery();
                          if (ok) {
                            _snack(isAr ? 'تم تعيين الصورة من جهازك كخلفية!' : 'Device photo set as background!');
                          }
                        },
                        icon: const Icon(Icons.add_photo_alternate_rounded),
                        label: Text(isAr ? 'اختيار صورة من الاستوديو' : 'Pick Photo from Gallery'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Text(
                  isAr ? 'تدرجات لونية فاخرة' : 'Luxury Gradients',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppBackgroundLayer.studioGradients.length - 1,
                    itemBuilder: (_, idx) {
                      final cols = AppBackgroundLayer.studioGradients[idx];
                      final selected = s.backgroundType == BackgroundType.solidGradient &&
                          s.backgroundGradientIndex == idx;
                      return GestureDetector(
                        onTap: () => c.updateSettings((st) => st.copyWith(
                              backgroundType: BackgroundType.solidGradient,
                              backgroundGradientIndex: idx,
                            )),
                        child: Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsetsDirectional.only(end: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: cols),
                            border: Border.all(
                              color: selected ? Colors.white : Colors.white.withValues(alpha: 0.2),
                              width: selected ? 2.5 : 1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Divider(height: 24),

                // Blur & Dim & Glass sliders
                _TuneSlider(
                  label: isAr ? 'ضبابية الخلفية (Blur)' : 'Background Blur',
                  value: s.backgroundBlur,
                  min: 0,
                  max: 24,
                  accent: accent,
                  fg: fg,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(backgroundBlur: v)),
                ),
                _TuneSlider(
                  label: isAr ? 'تعتيم الخلفية لوضوح النص' : 'Background Dimmer',
                  value: s.backgroundDim,
                  min: 0.05,
                  max: 0.85,
                  accent: accent,
                  fg: fg,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(backgroundDim: v)),
                ),
                _TuneSlider(
                  label: isAr ? 'شفافية البطاقات الزجاجية' : 'Glass Card Opacity',
                  value: s.glassOpacity,
                  min: 0.0,
                  max: 0.4,
                  accent: accent,
                  fg: fg,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(glassOpacity: v)),
                ),

                const SizedBox(height: 8),
                Text(
                  isAr ? 'لون التمييز الأساسي' : 'Accent Color',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final col in _accentChoices)
                      GestureDetector(
                        onTap: () => c.updateSettings(
                            (st) => st.copyWith(accentColorValue: col.toARGB32())),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: s.accentColorValue == col.toARGB32()
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'الوضع الليلي الداكن' : 'Dark Mode', style: TextStyle(color: fg)),
                  value: s.darkMode,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(darkMode: v)),
                ),
                if (s.darkMode)
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isAr ? 'وضع AMOLED الأسود الكامل (توفير البطارية)' : 'True AMOLED Black',
                      style: TextStyle(color: fg),
                    ),
                    value: s.amoledBlack,
                    activeThumbColor: accent,
                    onChanged: (v) => c.updateSettings((st) => st.copyWith(amoledBlack: v)),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // =========================================================
          // SECTION 3: TIMER BEHAVIOR, LANGUAGE & BACKUP
          // =========================================================
          _SectionTitle(
            icon: Icons.tune_rounded,
            title: isAr ? 'سلوك المؤقت والنظام' : 'Timer Rules & System',
            accent: accent,
            fg: fg,
          ),
          const SizedBox(height: 8),

          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'هدف الجلسات اليومي' : 'Daily Focus Goal', style: TextStyle(color: fg)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (s.dailyGoalSessions > 1) {
                            c.updateSettings((st) =>
                                st.copyWith(dailyGoalSessions: st.dailyGoalSessions - 1));
                          }
                        },
                        icon: Icon(Icons.remove_circle_outline, color: fg),
                      ),
                      Text(
                        '${s.dailyGoalSessions}',
                        style: TextStyle(fontWeight: FontWeight.w800, color: accent, fontSize: 16),
                      ),
                      IconButton(
                        onPressed: () {
                          if (s.dailyGoalSessions < 24) {
                            c.updateSettings((st) =>
                                st.copyWith(dailyGoalSessions: st.dailyGoalSessions + 1));
                          }
                        },
                        icon: Icon(Icons.add_circle_outline, color: fg),
                      ),
                    ],
                  ),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'بدء الاستراحة تلقائياً' : 'Auto-start Breaks', style: TextStyle(color: fg)),
                  value: s.autoStartBreak,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(autoStartBreak: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'بدء جلسة التركيز التالية تلقائياً' : 'Auto-start Focus', style: TextStyle(color: fg)),
                  value: s.autoStartFocus,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(autoStartFocus: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'إبقاء الشاشة مضاءة أثناء التركيز' : 'Keep Screen Awake', style: TextStyle(color: fg)),
                  value: s.keepScreenAwake,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(keepScreenAwake: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'وضع التركيز الصارم (كشف التشتت)' : 'Strict Focus Shield', style: TextStyle(color: fg)),
                  value: s.strictFocusMode,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(strictFocusMode: v)),
                ),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_rounded, color: accent),
                  title: Text(
                    isAr ? 'قفل التطبيقات المشتتة أثناء الدراسة' : 'Focus App Blocker',
                    style: TextStyle(color: fg, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    s.appLockEnabled
                        ? (isAr
                            ? 'مفعّل (${s.lockedAppPackages.length} تطبيق محدد)'
                            : 'Enabled (${s.lockedAppPackages.length} apps)')
                        : (isAr ? 'اختر التطبيقات لقفلها حتى انتهاء الوقت' : 'Choose apps to lock until timer ends'),
                    style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.65)),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: fg.withValues(alpha: 0.6)),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AppBlockerScreen(controller: c),
                    ),
                  ),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'تمرين التنفس الموجه أثناء الاستراحة' : 'Break Breathing Guide', style: TextStyle(color: fg)),
                  value: s.breakBreathingEnabled,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(breakBreathingEnabled: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'الاهتزاز والرد الحسي' : 'Haptics & Vibration', style: TextStyle(color: fg)),
                  value: s.vibrateEnabled,
                  activeThumbColor: accent,
                  onChanged: (v) => c.updateSettings((st) => st.copyWith(vibrateEnabled: v)),
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'إشعارات انتهاء الجلسة' : 'Completion Notifications', style: TextStyle(color: fg)),
                  value: s.notificationsEnabled,
                  activeThumbColor: accent,
                  onChanged: (v) async {
                    if (v) await NativeBridge.requestNotificationPermission();
                    c.updateSettings((st) => st.copyWith(notificationsEnabled: v));
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(isAr ? 'لغة التطبيق' : 'App Language', style: TextStyle(color: fg)),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {s.languageCode},
                    onSelectionChanged: (set) =>
                        c.updateSettings((st) => st.copyWith(languageCode: set.first)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ownerCtrl,
                  style: TextStyle(color: fg, fontSize: 13.5),
                  onChanged: (v) => c.updateSettings(
                    (st) => st.copyWith(ownerName: v.trim().isEmpty ? 'حسين علي' : v.trim()),
                  ),
                  decoration: InputDecoration(
                    labelText: isAr ? 'الاسم المعروض على التطبيق' : 'Creator / Owner Name',
                    filled: true,
                    fillColor: fg.withValues(alpha: 0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Backup & Export
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'النسخ الاحتياطي وتصدير البيانات' : 'Backup & Export',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: fg),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final jsonStr = c.exportBackupJson();
                          await Clipboard.setData(ClipboardData(text: jsonStr));
                          await NativeBridge.downloadExportFile(
                            'promodoro_hussein_backup.json',
                            jsonStr,
                          );
                          _snack(isAr ? 'تم نسخ وحفظ النسخة الاحتياطية JSON' : 'Backup JSON copied/downloaded');
                        },
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: Text(isAr ? 'تصدير JSON' : 'Export JSON'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final csv = c.exportSessionsCsv();
                          await Clipboard.setData(ClipboardData(text: csv));
                          await NativeBridge.downloadExportFile(
                            'promodoro_sessions.csv',
                            csv,
                          );
                          _snack(isAr ? 'تم تصدير تقرير الجلسات CSV' : 'CSV report exported');
                        },
                        icon: const Icon(Icons.table_chart_outlined, size: 18),
                        label: Text(isAr ? 'تصدير CSV' : 'Export CSV'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openImportDialog(context, c, isDark, isAr),
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: Text(isAr ? 'استيراد نسخة احتياطية JSON' : 'Import JSON Backup'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Owner Signature Card
          GlassCard(
            isDark: isDark,
            opacity: s.glassOpacity,
            borderColor: accent.withValues(alpha: 0.4),
            child: Row(
              children: [
                BrandIconWidget(controller: c, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'برومودورو — ${s.ownerName}' : 'Promodoro — ${s.ownerName}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: fg),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isAr
                            ? 'تطوير وبناء: ${s.ownerName} • متوافق مع Android و iOS و Web'
                            : 'Created by ${s.ownerName} • Android, iOS & Web',
                        style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.68)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _shaderName(LiveShaderStyle sh, bool isAr) {
    switch (sh) {
      case LiveShaderStyle.aurora:
        return isAr ? 'شفق قطبي' : 'Aurora';
      case LiveShaderStyle.starfield:
        return isAr ? 'فضاء ونجوم' : 'Starfield';
      case LiveShaderStyle.particles:
        return isAr ? 'جزيئات مضيئة' : 'Particles';
      case LiveShaderStyle.waves:
        return isAr ? 'أمواج ناعمة' : 'Waves';
      case LiveShaderStyle.embers:
        return isAr ? 'جمر دافئ' : 'Embers';
    }
  }

  void _openImportDialog(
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
        title: Text(isAr ? 'استيراد نسخة احتياطية' : 'Import Backup JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: isAr ? 'الصق نص JSON هنا...' : 'Paste backup JSON here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await c.importBackupJson(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              _snack(ok
                  ? (isAr ? 'تم استرجاع النسخة الاحتياطية بنجاح!' : 'Backup restored!')
                  : (isAr ? 'صيغة JSON غير صالحة' : 'Invalid JSON backup'));
            },
            child: Text(isAr ? 'استيراد' : 'Import'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accent;
  final Color fg;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.accent,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: accent, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg),
        ),
      ],
    );
  }
}

class _MockPhoneTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MockPhoneTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: 0.65)),
        ),
      ],
    );
  }
}

class _ShapeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color fg;
  final VoidCallback onTap;

  const _ShapeChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, color: fg)),
      selected: selected,
      selectedColor: accent.withValues(alpha: 0.25),
      backgroundColor: fg.withValues(alpha: 0.08),
      side: BorderSide(color: selected ? accent : Colors.transparent),
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}

class _TuneSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final Color accent;
  final Color fg;
  final ValueChanged<double> onChanged;

  const _TuneSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.accent,
    required this.fg,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.8))),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: accent,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
