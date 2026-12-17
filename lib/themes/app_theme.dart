import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

enum KyyWallpaperType {
  liquidGlass,
  klasik,
  cyber,
  fullcolor,
  doraemon,
  naylong,
  bubuDudu,
  anime,
}

enum KyyIconMotionMode {
  autoTheme,
  floatDrift,
  rainDiagonal,
  riseUp,
  orbitLoop,
  bouncePulse,
}

class KyyIconMotionOption {
  final KyyIconMotionMode mode;
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;

  const KyyIconMotionOption({
    required this.mode,
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
  });
}

const List<KyyIconMotionOption> kKyyIconMotionOptions = [
  KyyIconMotionOption(
    mode: KyyIconMotionMode.autoTheme,
    id: 'autoTheme',
    name: 'Ikuti Tema (Otomatis)',
    subtitle: 'Gaya gerak bawaan sesuai masing-masing tema',
    icon: Icons.auto_awesome_motion_rounded,
  ),
  KyyIconMotionOption(
    mode: KyyIconMotionMode.floatDrift,
    id: 'floatDrift',
    name: 'Melayang Bebas',
    subtitle: 'Bergerak santai ke segala arah dengan rotasi lembut',
    icon: Icons.air_rounded,
  ),
  KyyIconMotionOption(
    mode: KyyIconMotionMode.rainDiagonal,
    id: 'rainDiagonal',
    name: 'Jatuh Diagonal',
    subtitle: 'Turun menyamping seperti hujan sakura atau data cyber',
    icon: Icons.south_west_rounded,
  ),
  KyyIconMotionOption(
    mode: KyyIconMotionMode.riseUp,
    id: 'riseUp',
    name: 'Naik Mengapung',
    subtitle: 'Mengapung perlahan dari bawah ke atas seperti gelembung',
    icon: Icons.arrow_upward_rounded,
  ),
  KyyIconMotionOption(
    mode: KyyIconMotionMode.orbitLoop,
    id: 'orbitLoop',
    name: 'Orbit Melingkar',
    subtitle: 'Berputar lembut mengelilingi titik fokus latar',
    icon: Icons.track_changes_rounded,
  ),
  KyyIconMotionOption(
    mode: KyyIconMotionMode.bouncePulse,
    id: 'bouncePulse',
    name: 'Memantul Halus',
    subtitle: 'Naik-turun kenyal dengan efek membesar-mengecil',
    icon: Icons.sports_basketball_rounded,
  ),
];

KyyIconMotionOption getIconMotionOptionById(String id) {
  return kKyyIconMotionOptions.firstWhere(
    (e) => e.id == id,
    orElse: () => kKyyIconMotionOptions.first,
  );
}

class KyyTheme {
  final String id;
  final String name;
  final String subtitle;
  final String motionLabel;
  final Brightness brightness;
  final List<Color> bgGradient;
  final Color glassTint;
  final double glassOpacity;
  final double glassBlur;
  final Color glassBorder;
  final Color primary;
  final Color secondary;
  final Color accentSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color incomeColor;
  final Color expenseColor;
  final IconData appIcon;
  final IconData homeIcon;
  final IconData historyIcon;
  final IconData budgetIcon;
  final IconData settingsIcon;
  final IconData aiIcon;
  final IconData floatingIcon;
  final IconData floatingIconAlt;
  final KyyWallpaperType wallpaperType;
  final KyyIconMotionMode defaultMotionMode;
  final String defaultTransitionId;

  const KyyTheme({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.motionLabel,
    required this.brightness,
    required this.bgGradient,
    required this.glassTint,
    required this.glassOpacity,
    required this.glassBlur,
    required this.glassBorder,
    required this.primary,
    required this.secondary,
    required this.accentSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.incomeColor,
    required this.expenseColor,
    required this.appIcon,
    required this.homeIcon,
    required this.historyIcon,
    required this.budgetIcon,
    required this.settingsIcon,
    required this.aiIcon,
    required this.floatingIcon,
    required this.floatingIconAlt,
    required this.wallpaperType,
    required this.defaultMotionMode,
    required this.defaultTransitionId,
  });

  ThemeData toThemeData() {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: primary.computeLuminance() > 0.55 ? const Color(0xFF101318) : Colors.white,
        secondary: secondary,
        onSecondary: secondary.computeLuminance() > 0.55 ? const Color(0xFF101318) : Colors.white,
        error: expenseColor,
        onError: Colors.white,
        surface: glassTint.withOpacity(isDark ? 0.85 : 0.90),
        onSurface: textPrimary,
      ),
      textTheme: (isDark ? ThemeData.dark() : ThemeData.light()).textTheme.apply(
            bodyColor: textPrimary,
            displayColor: textPrimary,
          ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: glassBorder.withOpacity(0.28),
        thumbColor: primary,
        overlayColor: primary.withOpacity(0.18),
        valueIndicatorColor: primary,
        valueIndicatorTextStyle: TextStyle(
          color: primary.computeLuminance() > 0.55 ? const Color(0xFF101318) : Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(isDark ? 0.08 : 0.55),
        labelStyle: TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.8)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: glassBorder.withOpacity(0.55)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: glassBorder.withOpacity(0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.8),
        ),
      ),
      cardColor: glassTint.withOpacity(glassOpacity),
      dividerColor: glassBorder.withOpacity(0.28),
      useMaterial3: true,
    );
  }
}

const List<KyyTheme> kKyyThemes = [
  KyyTheme(
    id: 'liquid_glass',
    name: 'Liquid Glass',
    subtitle: 'Kaca cair bening • Refraksi aurora',
    motionLabel: 'Aurora & gelembung melayang',
    brightness: Brightness.dark,
    bgGradient: [Color(0xFF0A1424), Color(0xFF142D4C), Color(0xFF2B1E4A)],
    glassTint: Color(0xFFE6F4FF),
    glassOpacity: 0.14,
    glassBlur: 18,
    glassBorder: Color(0xB3FFFFFF),
    primary: Color(0xFF67E8F9),
    secondary: Color(0xFFC4B5FD),
    accentSoft: Color(0xFF38BDF8),
    textPrimary: Color(0xFFF8FCFF),
    textSecondary: Color(0xFFB9D3EA),
    incomeColor: Color(0xFF4ADE80),
    expenseColor: Color(0xFFFB7185),
    appIcon: Icons.water_drop_rounded,
    homeIcon: Icons.space_dashboard_rounded,
    historyIcon: Icons.receipt_long_rounded,
    budgetIcon: Icons.donut_large_rounded,
    settingsIcon: Icons.tune_rounded,
    aiIcon: Icons.auto_awesome_rounded,
    floatingIcon: Icons.water_drop_outlined,
    floatingIconAlt: Icons.blur_circular_rounded,
    wallpaperType: KyyWallpaperType.liquidGlass,
    defaultMotionMode: KyyIconMotionMode.floatDrift,
    defaultTransitionId: 'liquid_glass',
  ),
  KyyTheme(
    id: 'klasik',
    name: 'Klasik',
    subtitle: 'Elegan emerald & emas • Geometri',
    motionLabel: 'Crest emas berputar orbit',
    brightness: Brightness.dark,
    bgGradient: [Color(0xFF0B1512), Color(0xFF112620), Color(0xFF0C1A16)],
    glassTint: Color(0xFF18362D),
    glassOpacity: 0.42,
    glassBlur: 12,
    glassBorder: Color(0x66D4AF37),
    primary: Color(0xFFD4AF37),
    secondary: Color(0xFF34D399),
    accentSoft: Color(0xFF10B981),
    textPrimary: Color(0xFFF7F4EA),
    textSecondary: Color(0xFFB4C5BC),
    incomeColor: Color(0xFF4ADE80),
    expenseColor: Color(0xFFF87171),
    appIcon: Icons.account_balance_wallet_rounded,
    homeIcon: Icons.home_rounded,
    historyIcon: Icons.history_rounded,
    budgetIcon: Icons.pie_chart_rounded,
    settingsIcon: Icons.settings_rounded,
    aiIcon: Icons.auto_fix_high_rounded,
    floatingIcon: Icons.diamond_outlined,
    floatingIconAlt: Icons.monetization_on_outlined,
    wallpaperType: KyyWallpaperType.klasik,
    defaultMotionMode: KyyIconMotionMode.orbitLoop,
    defaultTransitionId: 'fade_smooth',
  ),
  KyyTheme(
    id: 'cyber',
    name: 'Cyber',
    subtitle: 'Hitam tegas • Merah neon • Grid',
    motionLabel: 'Scanline laser & hujan neon',
    brightness: Brightness.dark,
    bgGradient: [Color(0xFF07070A), Color(0xFF19080E), Color(0xFF0A141D)],
    glassTint: Color(0xFF1A1015),
    glassOpacity: 0.48,
    glassBlur: 14,
    glassBorder: Color(0x88FF2E63),
    primary: Color(0xFFFF2E63),
    secondary: Color(0xFF08D9D6),
    accentSoft: Color(0xFFFF5C8A),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFB6AEB5),
    incomeColor: Color(0xFF08D9D6),
    expenseColor: Color(0xFFFF4D6D),
    appIcon: Icons.bolt_rounded,
    homeIcon: Icons.developer_board_rounded,
    historyIcon: Icons.terminal_rounded,
    budgetIcon: Icons.ssid_chart_rounded,
    settingsIcon: Icons.memory_rounded,
    aiIcon: Icons.hub_rounded,
    floatingIcon: Icons.hexagon_outlined,
    floatingIconAlt: Icons.electric_bolt_outlined,
    wallpaperType: KyyWallpaperType.cyber,
    defaultMotionMode: KyyIconMotionMode.rainDiagonal,
    defaultTransitionId: 'cyber_glitch',
  ),
  KyyTheme(
    id: 'fullcolor',
    name: 'Fullcolor',
    subtitle: 'Gradien spektrum • Prisma bokeh',
    motionLabel: 'Bokeh prisma & ikon memantul',
    brightness: Brightness.dark,
    bgGradient: [Color(0xFF2D0B59), Color(0xFF8C1D6B), Color(0xFF146C94)],
    glassTint: Color(0xFFFFFFFF),
    glassOpacity: 0.16,
    glassBlur: 16,
    glassBorder: Color(0x99FFFFFF),
    primary: Color(0xFFFFC93C),
    secondary: Color(0xFFFF5DA2),
    accentSoft: Color(0xFF00E5FF),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFEBD9F5),
    incomeColor: Color(0xFF5EEAD4),
    expenseColor: Color(0xFFFFA6C1),
    appIcon: Icons.color_lens_rounded,
    homeIcon: Icons.grid_view_rounded,
    historyIcon: Icons.view_timeline_rounded,
    budgetIcon: Icons.bubble_chart_rounded,
    settingsIcon: Icons.palette_rounded,
    aiIcon: Icons.auto_fix_high_rounded,
    floatingIcon: Icons.interests_outlined,
    floatingIconAlt: Icons.auto_awesome_outlined,
    wallpaperType: KyyWallpaperType.fullcolor,
    defaultMotionMode: KyyIconMotionMode.bouncePulse,
    defaultTransitionId: 'zoom_pulse',
  ),
  KyyTheme(
    id: 'doraemon',
    name: 'Doraemon',
    subtitle: 'Biru langit • Lonceng & awan',
    motionLabel: 'Awan bergerak & lonceng berayun',
    brightness: Brightness.light,
    bgGradient: [Color(0xFF009BE5), Color(0xFF36BDF2), Color(0xFFD6F3FF)],
    glassTint: Color(0xFFFFFFFF),
    glassOpacity: 0.56,
    glassBlur: 16,
    glassBorder: Color(0xCCFFFFFF),
    primary: Color(0xFFD90429),
    secondary: Color(0xFFFFB703),
    accentSoft: Color(0xFF0077B6),
    textPrimary: Color(0xFF0A2438),
    textSecondary: Color(0xFF2D5573),
    incomeColor: Color(0xFF047857),
    expenseColor: Color(0xFFC1121F),
    appIcon: Icons.notifications_active_rounded,
    homeIcon: Icons.cottage_rounded,
    historyIcon: Icons.inventory_2_rounded,
    budgetIcon: Icons.savings_rounded,
    settingsIcon: Icons.build_circle_rounded,
    aiIcon: Icons.rocket_launch_rounded,
    floatingIcon: Icons.cloud_outlined,
    floatingIconAlt: Icons.notifications_none_rounded,
    wallpaperType: KyyWallpaperType.doraemon,
    defaultMotionMode: KyyIconMotionMode.floatDrift,
    defaultTransitionId: 'slide_up',
  ),
  KyyTheme(
    id: 'naylong',
    name: 'Naylong',
    subtitle: 'Kuning ceria • Gelembung dino',
    motionLabel: 'Ombak hangat & bintang naik',
    brightness: Brightness.light,
    bgGradient: [Color(0xFFFFE66D), Color(0xFFFFC15E), Color(0xFFFFF3C4)],
    glassTint: Color(0xFFFFFFFF),
    glassOpacity: 0.58,
    glassBlur: 14,
    glassBorder: Color(0xD9FFFFFF),
    primary: Color(0xFFE76F51),
    secondary: Color(0xFF2A9D8F),
    accentSoft: Color(0xFFF4A261),
    textPrimary: Color(0xFF3B240E),
    textSecondary: Color(0xFF6E4B23),
    incomeColor: Color(0xFF15803D),
    expenseColor: Color(0xFFDC2626),
    appIcon: Icons.emoji_emotions_rounded,
    homeIcon: Icons.home_filled,
    historyIcon: Icons.menu_book_rounded,
    budgetIcon: Icons.track_changes_rounded,
    settingsIcon: Icons.sentiment_very_satisfied_rounded,
    aiIcon: Icons.star_rounded,
    floatingIcon: Icons.egg_outlined,
    floatingIconAlt: Icons.star_outline_rounded,
    wallpaperType: KyyWallpaperType.naylong,
    defaultMotionMode: KyyIconMotionMode.riseUp,
    defaultTransitionId: 'zoom_pulse',
  ),
  KyyTheme(
    id: 'bubu_dudu',
    name: 'Bubu Dudu',
    subtitle: 'Pastel cream & pink • Hati lembut',
    motionLabel: 'Halo pastel & hati mengapung',
    brightness: Brightness.light,
    bgGradient: [Color(0xFFFFEEF2), Color(0xFFFCE1E4), Color(0xFFF5E6D3)],
    glassTint: Color(0xFFFFFFFF),
    glassOpacity: 0.62,
    glassBlur: 16,
    glassBorder: Color(0xE6FFFFFF),
    primary: Color(0xFFD96B8C),
    secondary: Color(0xFF8D6E63),
    accentSoft: Color(0xFFF4A7B9),
    textPrimary: Color(0xFF422C2A),
    textSecondary: Color(0xFF7B5E57),
    incomeColor: Color(0xFF0F766E),
    expenseColor: Color(0xFFBE123C),
    appIcon: Icons.favorite_rounded,
    homeIcon: Icons.home_rounded,
    historyIcon: Icons.favorite_border_rounded,
    budgetIcon: Icons.cake_rounded,
    settingsIcon: Icons.spa_rounded,
    aiIcon: Icons.volunteer_activism_rounded,
    floatingIcon: Icons.favorite_outline_rounded,
    floatingIconAlt: Icons.pets_outlined,
    wallpaperType: KyyWallpaperType.bubuDudu,
    defaultMotionMode: KyyIconMotionMode.riseUp,
    defaultTransitionId: 'slide_right',
  ),
  KyyTheme(
    id: 'anime',
    name: 'Anime',
    subtitle: 'Senja ungu-magenta • Sakura',
    motionLabel: 'Speedline & hujan kelopak sakura',
    brightness: Brightness.dark,
    bgGradient: [Color(0xFF140D2E), Color(0xFF3E194D), Color(0xFF8F2D56)],
    glassTint: Color(0xFF28163A),
    glassOpacity: 0.42,
    glassBlur: 15,
    glassBorder: Color(0x88FF9ECA),
    primary: Color(0xFFFF75A0),
    secondary: Color(0xFF72EFDD),
    accentSoft: Color(0xFFC77DFF),
    textPrimary: Color(0xFFFFF7FB),
    textSecondary: Color(0xFFE0BDD0),
    incomeColor: Color(0xFF72EFDD),
    expenseColor: Color(0xFFFF6B8A),
    appIcon: Icons.local_florist_rounded,
    homeIcon: Icons.brightness_4_rounded,
    historyIcon: Icons.auto_stories_rounded,
    budgetIcon: Icons.analytics_rounded,
    settingsIcon: Icons.settings_suggest_rounded,
    aiIcon: Icons.flare_rounded,
    floatingIcon: Icons.local_florist_outlined,
    floatingIconAlt: Icons.nights_stay_outlined,
    wallpaperType: KyyWallpaperType.anime,
    defaultMotionMode: KyyIconMotionMode.rainDiagonal,
    defaultTransitionId: 'anime_slash',
  ),
];

KyyTheme getKyyThemeById(String id) {
  return kKyyThemes.firstWhere((t) => t.id == id, orElse: () => kKyyThemes.first);
}

class ThemeWallpaperBackground extends StatefulWidget {
  final KyyTheme theme;
  final Widget child;
  final bool animateBg;
  final bool floatingIconsEnabled;
  final double animSpeed;
  final int iconCount;
  final double iconOpacity;
  final String iconMotionModeId;

  const ThemeWallpaperBackground({
    super.key,
    required this.theme,
    required this.child,
    this.animateBg = true,
    this.floatingIconsEnabled = true,
    this.animSpeed = 1.0,
    this.iconCount = 8,
    this.iconOpacity = 0.18,
    this.iconMotionModeId = 'autoTheme',
  });

  @override
  State<ThemeWallpaperBackground> createState() => _ThemeWallpaperBackgroundState();
}

class _ThemeWallpaperBackgroundState extends State<ThemeWallpaperBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _phase = ValueNotifier<double>(0.22);
  Duration _lastElapsed = Duration.zero;

  bool get _shouldAnimate => widget.animateBg || widget.floatingIconsEnabled;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    if (_shouldAnimate) {
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt <= 0 || dt > 0.25) return;
    final clampedSpeed = widget.animSpeed.clamp(0.25, 3.0);
    _phase.value = (_phase.value + dt * (clampedSpeed / 14.0)) % 1.0;
  }

  @override
  void didUpdateWidget(covariant ThemeWallpaperBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_shouldAnimate && !_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else if (!_shouldAnimate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _phase.dispose();
    super.dispose();
  }

  KyyIconMotionMode get _resolvedMotion {
    final option = getIconMotionOptionById(widget.iconMotionModeId);
    if (option.mode == KyyIconMotionMode.autoTheme) {
      return widget.theme.defaultMotionMode;
    }
    return option.mode;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.theme.bgGradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: LayoutBuilder(
              builder: (_, constraints) {
                final size = Size(
                  constraints.maxWidth.isFinite ? constraints.maxWidth : 400,
                  constraints.maxHeight.isFinite ? constraints.maxHeight : 800,
                );
                return ValueListenableBuilder<double>(
                  valueListenable: _phase,
                  builder: (_, p, __) {
                    final bgProgress = widget.animateBg ? p : 0.22;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _KyyWallpaperPainter(
                            theme: widget.theme,
                            progress: bgProgress,
                          ),
                        ),
                        if (widget.floatingIconsEnabled)
                          ..._buildFloatingIcons(p, size),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }

  List<Widget> _buildFloatingIcons(double t, Size screen) {
    final count = widget.iconCount.clamp(1, 18);
    final motion = _resolvedMotion;
    final angle = t * 2 * math.pi;
    final opacity = widget.iconOpacity.clamp(0.04, 0.45);
    final isCompact = screen.height < 220;
    final items = <Widget>[];

    for (int i = 0; i < count; i++) {
      final seedX = ((i * 0.271 + 0.09) % 0.88);
      final seedY = ((i * 0.317 + 0.08) % 0.86);
      double x = seedX * screen.width;
      double y = seedY * screen.height;
      double rot = math.sin(angle + i) * 0.30;
      double scale = 1.0;

      switch (motion) {
        case KyyIconMotionMode.autoTheme:
        case KyyIconMotionMode.floatDrift:
          x += math.sin(angle + i * 1.45) * (isCompact ? 12 : 22);
          y += math.cos(angle + i * 1.15) * (isCompact ? 10 : 26);
          rot = math.sin(angle + i * 0.9) * 0.35;
          break;

        case KyyIconMotionMode.rainDiagonal:
          final spanW = screen.width + 60;
          final spanH = screen.height + 60;
          final travel = (t + i / count) % 1.0;
          y = (travel * spanH) - 30;
          x = ((seedX * spanW - travel * spanW * 0.45) % spanW + spanW) % spanW - 30;
          rot = angle * (i.isEven ? 1.0 : -1.0);
          break;

        case KyyIconMotionMode.riseUp:
          final spanH = screen.height + 60;
          final travel = (t + i / count) % 1.0;
          y = spanH - (travel * spanH) - 30;
          x += math.sin(angle * 2 + i * 1.3) * (isCompact ? 10 : 20);
          rot = math.sin(angle + i) * 0.22;
          break;

        case KyyIconMotionMode.orbitLoop:
          final radius = (isCompact ? 14.0 : 32.0) + (i % 3) * (isCompact ? 6.0 : 12.0);
          final dir = i.isEven ? 1.0 : -1.0;
          x += math.cos(angle * dir + i * 1.1) * radius;
          y += math.sin(angle * dir + i * 1.1) * radius;
          rot = angle * dir * 0.6;
          break;

        case KyyIconMotionMode.bouncePulse:
          final wave = (math.sin(angle * 2 + i * 1.2)).abs();
          y -= wave * (isCompact ? 16 : 36);
          x += math.sin(angle + i) * (isCompact ? 8 : 14);
          scale = 0.85 + wave * 0.32;
          rot = math.sin(angle + i) * 0.20;
          break;
      }

      final iconSize = isCompact
          ? 14.0 + (i % 3) * 4.0
          : 20.0 + (i % 4) * 7.0;

      items.add(
        Positioned(
          left: x,
          top: y,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: rot,
              child: Transform.scale(
                scale: scale,
                child: Icon(
                  i.isEven ? widget.theme.floatingIcon : widget.theme.floatingIconAlt,
                  size: iconSize,
                  color: (i.isEven ? widget.theme.primary : widget.theme.secondary)
                      .withOpacity(opacity),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return items;
  }
}

class _KyyWallpaperPainter extends CustomPainter {
  final KyyTheme theme;
  final double progress;

  _KyyWallpaperPainter({required this.theme, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;
    final pPrimary = Paint()..color = theme.primary.withOpacity(0.18);
    final isCompact = size.height < 220;
    final orbScale = isCompact ? 0.36 : 1.0;

    switch (theme.wallpaperType) {
      case KyyWallpaperType.liquidGlass:
        for (int i = 0; i < 4; i++) {
          final cx = size.width * (0.16 + i * 0.24) + math.sin(t + i * 1.2) * (36 * orbScale);
          final cy = size.height * (0.18 + (i % 2) * 0.45) + math.cos(t + i * 1.5) * (44 * orbScale);
          final r = (105.0 + (i % 2) * 44) * orbScale;
          final orbColor = i.isEven ? theme.primary : (i == 1 ? theme.secondary : theme.accentSoft);
          final shader = RadialGradient(
            colors: [orbColor.withOpacity(0.36), orbColor.withOpacity(0.02)],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
          canvas.drawCircle(Offset(cx, cy), r, Paint()..shader = shader);
        }
        for (int i = 0; i < 6; i++) {
          final rx = size.width * ((i * 0.21 + 0.10) % 0.92) + math.sin(t + i) * (18 * orbScale);
          final ry = size.height * ((i * 0.23 + 0.15) % 0.85) + math.cos(t + i * 0.8) * (22 * orbScale);
          final rr = (22.0 + (i % 3) * 18) * orbScale;
          canvas.drawCircle(
            Offset(rx, ry),
            rr,
            Paint()
              ..color = Colors.white.withOpacity(0.18)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
          canvas.drawArc(
            Rect.fromCircle(center: Offset(rx, ry), radius: math.max(4, rr - 4)),
            -2.4 + math.sin(t + i) * 0.3,
            1.2,
            false,
            Paint()
              ..color = Colors.white.withOpacity(0.34)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..strokeCap = StrokeCap.round,
          );
        }
        break;

      case KyyWallpaperType.klasik:
        final line = Paint()
          ..color = theme.primary.withOpacity(0.11)
          ..strokeWidth = 1;
        final gap = isCompact ? 32.0 : 62.0;
        final shift = (progress * gap) % gap;
        for (double i = -size.height; i < size.width + size.height; i += gap) {
          canvas.drawLine(Offset(i + shift, 0), Offset(i + shift + size.height * 0.6, size.height), line);
        }
        for (int i = 0; i < 3; i++) {
          final cx = size.width * (0.2 + i * 0.3);
          final cy = size.height * (0.25 + (i % 2) * 0.45);
          final rr = (40.0 + i * 16) * orbScale;
          canvas.save();
          canvas.translate(cx, cy);
          canvas.rotate(t * (i.isEven ? 0.5 : -0.5));
          canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: rr, height: rr),
            Paint()
              ..color = theme.primary.withOpacity(0.18)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
          canvas.restore();
        }
        canvas.drawCircle(
          Offset(size.width * 0.82, size.height * 0.2),
          (120 + math.sin(t) * 14) * orbScale,
          Paint()..color = theme.secondary.withOpacity(0.10),
        );
        break;

      case KyyWallpaperType.cyber:
        final step = isCompact ? 20.0 : 36.0;
        final gridPaint = Paint()
          ..color = theme.secondary.withOpacity(0.08 + 0.05 * math.sin(t * 2))
          ..strokeWidth = 1;
        for (double x = 0; x < size.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
        }
        for (double y = 0; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
        }
        final scanY1 = (progress * 1.5 % 1.0) * size.height;
        final scanY2 = ((progress * 1.5 + 0.5) % 1.0) * size.height;
        canvas.drawRect(
          Rect.fromLTWH(0, scanY1, size.width, 2.5),
          Paint()..color = theme.primary.withOpacity(0.38),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, scanY2, size.width, 1.5),
          Paint()..color = theme.secondary.withOpacity(0.28),
        );
        canvas.drawCircle(
          Offset(size.width * 0.78, size.height * 0.26),
          (105 + math.sin(t * 2) * 14) * orbScale,
          pPrimary,
        );
        break;

      case KyyWallpaperType.fullcolor:
        final colors = [
          const Color(0xFFFFC93C),
          const Color(0xFFFF5DA2),
          const Color(0xFF00E5FF),
          const Color(0xFF9B5DE5),
        ];
        for (int i = 0; i < 4; i++) {
          final cx = size.width * (0.18 + 0.22 * i) + math.sin(t + i) * (36 * orbScale);
          final cy = size.height * (0.24 + (i % 2) * 0.46) + math.cos(t + i * 1.3) * (32 * orbScale);
          final r = 115.0 * orbScale;
          final shader = RadialGradient(
            colors: [colors[i].withOpacity(0.36), Colors.transparent],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
          canvas.drawCircle(Offset(cx, cy), r, Paint()..shader = shader);
        }
        for (int i = 0; i < 6; i++) {
          final rx = size.width * ((i * 0.19 + 0.08) % 0.92);
          final ry = (progress * size.height + i * (size.height / 5)) % (size.height + 20) - 10;
          canvas.save();
          canvas.translate(rx, ry);
          canvas.rotate(t * 2 + i);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 12 * orbScale + 4, height: 4 * orbScale + 2),
              const Radius.circular(3),
            ),
            Paint()..color = colors[i % colors.length].withOpacity(0.36),
          );
          canvas.restore();
        }
        break;

      case KyyWallpaperType.doraemon:
        final cloudPaint = Paint()..color = Colors.white.withOpacity(0.42);
        for (int i = 0; i < 4; i++) {
          final baseX = ((size.width * (0.1 + i * 0.28) + progress * (size.width + 100)) % (size.width + 120)) - 60;
          final baseY = size.height * (0.2 + (i % 3) * 0.28);
          final s = orbScale * (isCompact ? 1.15 : 1.0);
          canvas.drawCircle(Offset(baseX, baseY), 26 * s, cloudPaint);
          canvas.drawCircle(Offset(baseX + 24 * s, baseY - 10 * s), 32 * s, cloudPaint);
          canvas.drawCircle(Offset(baseX + 50 * s, baseY), 24 * s, cloudPaint);
        }
        final bellCenter = Offset(size.width * 0.85, size.height * 0.24);
        canvas.drawCircle(bellCenter, (36 + math.sin(t * 2) * 4) * orbScale, Paint()..color = theme.secondary.withOpacity(0.28));
        canvas.drawCircle(
          bellCenter,
          36 * orbScale,
          Paint()
            ..color = theme.primary.withOpacity(0.26)
            ..style = PaintingStyle.stroke
            ..strokeWidth = isCompact ? 1.8 : 3,
        );
        break;

      case KyyWallpaperType.naylong:
        final wavePath = Path()..moveTo(0, size.height * 0.78);
        for (double x = 0; x <= size.width; x += 18) {
          final y = size.height * 0.78 + math.sin(x / size.width * 2 * math.pi + t * 2) * (16 * orbScale);
          wavePath.lineTo(x, y);
        }
        wavePath
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(wavePath, Paint()..color = theme.primary.withOpacity(0.20));

        final wave2 = Path()..moveTo(0, size.height * 0.86);
        for (double x = 0; x <= size.width; x += 18) {
          final y = size.height * 0.86 + math.cos(x / size.width * 2 * math.pi - t * 2) * (12 * orbScale);
          wave2.lineTo(x, y);
        }
        wave2
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(wave2, Paint()..color = theme.secondary.withOpacity(0.18));

        for (int i = 0; i < 8; i++) {
          final cx = size.width * ((i * 0.17 + 0.08) % 0.92) + math.sin(t + i) * (14 * orbScale);
          final cy = size.height - ((progress * size.height * 1.1 + i * (size.height / 6)) % (size.height + 30));
          canvas.drawCircle(
            Offset(cx, cy),
            (14 + (i % 3) * 10.0) * orbScale,
            Paint()..color = Colors.white.withOpacity(0.30),
          );
        }
        break;

      case KyyWallpaperType.bubuDudu:
        for (int i = 0; i < 5; i++) {
          final cx = size.width * (0.15 + i * 0.2) + math.sin(t + i) * (18 * orbScale);
          final cy = size.height * (0.18 + (i % 3) * 0.28) + math.cos(t + i) * (20 * orbScale);
          final r = (48 + (i % 2) * 26.0) * orbScale;
          canvas.drawCircle(
            Offset(cx, cy),
            r + math.sin(t * 2 + i) * 6 * orbScale,
            Paint()..color = (i.isEven ? theme.primary : theme.secondary).withOpacity(0.14),
          );
        }
        for (int i = 0; i < 6; i++) {
          final hx = size.width * ((i * 0.22 + 0.10) % 0.90) + math.sin(t * 2 + i) * (10 * orbScale);
          final hy = size.height - ((progress * size.height + i * (size.height / 5)) % (size.height + 24));
          final hs = (8.0 + (i % 3) * 4.0) * (isCompact ? 0.8 : 1.1);
          _drawHeart(canvas, Offset(hx, hy), hs, Paint()..color = theme.primary.withOpacity(0.24));
        }
        break;

      case KyyWallpaperType.anime:
        final moonCenter = Offset(size.width * 0.80, size.height * 0.22);
        canvas.drawCircle(moonCenter, (58 + math.sin(t) * 6) * orbScale, Paint()..color = theme.primary.withOpacity(0.18));
        canvas.drawCircle(moonCenter, 36 * orbScale, Paint()..color = Colors.white.withOpacity(0.24));
        canvas.drawCircle(
          moonCenter.translate(12 * orbScale, -8 * orbScale),
          32 * orbScale,
          Paint()..color = theme.bgGradient.first.withOpacity(0.90),
        );

        final speedPaint = Paint()
          ..color = theme.secondary.withOpacity(0.11)
          ..strokeWidth = 1.4;
        for (int i = 0; i < 10; i++) {
          final x = (i * (isCompact ? 38.0 : 68.0) + progress * 220) % (size.width + 120) - 60;
          canvas.drawLine(Offset(x, 0), Offset(x - size.height * 0.35, size.height), speedPaint);
        }
        for (int i = 0; i < 12; i++) {
          final sx = (size.width * ((i * 0.23) % 1.0) + math.sin(t + i) * (26 * orbScale)) % size.width;
          final sy = (progress * size.height + i * (size.height / 9)) % (size.height + 20);
          canvas.save();
          canvas.translate(sx, sy);
          canvas.rotate(t * 2 + i);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 10 * (isCompact ? 0.75 : 1.1), height: 6 * (isCompact ? 0.75 : 1.1)),
            Paint()..color = theme.primary.withOpacity(0.36),
          );
          canvas.restore();
        }
        break;
    }

    final topSheen = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white.withOpacity(theme.brightness == Brightness.dark ? 0.06 : 0.22), Colors.transparent],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.28));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.28), Paint()..shader = topSheen);
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy + size * 0.35);
    path.cubicTo(
      center.dx + size,
      center.dy - size * 0.2,
      center.dx + size * 0.65,
      center.dy - size,
      center.dx,
      center.dy - size * 0.35,
    );
    path.cubicTo(
      center.dx - size * 0.65,
      center.dy - size,
      center.dx - size,
      center.dy - size * 0.2,
      center.dx,
      center.dy + size * 0.35,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _KyyWallpaperPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.theme.id != theme.id;
}
