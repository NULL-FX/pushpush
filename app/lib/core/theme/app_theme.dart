import 'package:flutter/material.dart';

/// RACE CONTROL 视觉体系：石墨夜底、计时琥珀、单一实时红。
///
/// 设计原则（对齐 Apple HIG）：
/// - 一种颜色只表达一件事：琥珀=计时/主操作/焦点，红=LIVE/录制/告警，
///   蓝=次要数据（AC 等），绿=已连接；
/// - 字体只用两族：Segoe UI 负责界面与正文，Bahnschrift 负责数字与标题；
/// - 卡片分三级：Board（主板卡）/ Panel（标准面板）/ Tile（内嵌瓦片）；
/// - 动效克制：只保留入场、数值累加与图表游标，并尊重“减少动态效果”。
class AppTheme {
  const AppTheme._();

  // ---- 深色 token ----
  static const Color darkBackground = Color(0xFF08090B);
  static const Color darkSurface = Color(0xFF13161B);
  static const Color darkSurfaceAlt = Color(0xFF1A1E25);
  static const Color darkCard = darkSurface;
  static const Color darkCardAlt = darkSurfaceAlt;
  static const Color raised = darkSurfaceAlt;
  static const Color line = Color(0xFF262B34);
  static const Color hairline = Color(0xFF1D222A);
  static const Color text = Color(0xFFF5F6F8);
  static const Color muted = Color(0xFFA9B0BB);
  static const Color textTertiary = Color(0xFF7E8692);
  static const Color panel = Color(0xFF0E1116);

  // ---- 浅色 token ----
  static const Color lightBackground = Color(0xFFF2F2F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF6F6F9);
  static const Color lightText = Color(0xFF17181C);
  static const Color lightMuted = Color(0xFF5C626C);
  static const Color lightAccent = Color(0xFFA86400);
  static const Color lightSignal = Color(0xFFD70015);

  // ---- 语义色 ----
  /// 计时琥珀：计时、主操作、焦点。
  static const Color accent = Color(0xFFFFB020);
  static const Color accentBright = Color(0xFFFFD27A);
  static const Color accentDeep = Color(0xFF8A5A00);

  /// 实时红：仅 LIVE / 录制 / 告警。
  static const Color signal = Color(0xFFFF453A);
  static const Color signalDeep = Color(0xFF8C1D16);

  /// 浅蓝：AC 等次要数据。
  static const Color info = Color(0xFF6AA9FF);

  /// 状态绿：已连接。
  static const Color success = Color(0xFF32D74B);

  /// 提醒黄：非阻断提示。
  static const Color warning = Color(0xFFFFD60A);

  // ---- 形状 ----
  static const double boardRadius = 20;
  static const double panelRadius = 16;
  static const double tileRadius = 12;
  static const double controlRadius = 10;
  static const double cardRadius = panelRadius;

  // ---- 间距 ----
  static const double gutter = 24;
  static const double gap = 16;

  static const List<String> _displayFallback = ['Segoe UI', 'Microsoft YaHei'];
  static const List<String> _bodyFallback = ['Microsoft YaHei UI', 'Microsoft YaHei'];

  // ThemeData 构建包含 ColorScheme.fromSeed 与大量组件主题，开销明显；
  // 主题在运行期不会变化，构建一次即可复用，避免 App 重建时重复计算。
  static final ThemeData _darkTheme = _build(Brightness.dark);
  static final ThemeData _lightTheme = _build(Brightness.light);

  static ThemeData dark() => _darkTheme;

  static ThemeData light() => _lightTheme;

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? darkBackground : lightBackground;
    final surface = isDark ? darkSurface : lightSurface;
    final surfaceAlt = isDark ? darkSurfaceAlt : lightSurfaceAlt;
    final onSurface = isDark ? text : lightText;
    final onSurfaceVariant = isDark ? muted : lightMuted;
    final outline = isDark ? line : const Color(0xFFE3E3E9);
    final outlineVariant = isDark ? hairline : const Color(0xFFEDEDF1);
    final primary = isDark ? accent : lightAccent;
    final onPrimary = isDark ? const Color(0xFF171300) : Colors.white;
    final infoColor = isDark ? info : const Color(0xFF0A63D6);
    final danger = isDark ? signal : lightSignal;

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer:
          isDark ? accent.withValues(alpha: 0.16) : const Color(0xFFF6E4C6),
      onPrimaryContainer:
          isDark ? accentBright : const Color(0xFF3A2500),
      secondary: infoColor,
      onSecondary: isDark ? darkBackground : Colors.white,
      tertiary: danger,
      onTertiary: Colors.white,
      error: danger,
      onError: Colors.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainerHighest: surfaceAlt,
      outline: outline,
      outlineVariant: outlineVariant,
    );

    final baseText = ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Segoe UI',
      fontFamilyFallback: _bodyFallback,
    ).textTheme;

    TextStyle displayStyle(TextStyle? base, double size, {double spacing = -0.8}) {
      return (base ?? const TextStyle()).copyWith(
        fontFamily: 'Bahnschrift',
        fontFamilyFallback: _displayFallback,
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: spacing,
        height: 1.08,
        color: onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
    }

    TextStyle bodyStyle(TextStyle? base, double size, {double height = 1.45}) {
      return (base ?? const TextStyle()).copyWith(
        fontFamily: 'Segoe UI',
        fontFamilyFallback: _bodyFallback,
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: height,
        letterSpacing: 0,
        color: onSurface,
      );
    }

    TextStyle labelStyle(
      TextStyle? base,
      double size, {
      double letterSpacing = 0.4,
      FontWeight weight = FontWeight.w600,
      Color? color,
    }) {
      return (base ?? const TextStyle()).copyWith(
        fontFamily: 'Bahnschrift',
        fontFamilyFallback: _displayFallback,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? onSurfaceVariant,
      );
    }

    final textTheme = baseText.copyWith(
      displayLarge: displayStyle(baseText.displayLarge, 54, spacing: -1.6),
      displayMedium: displayStyle(baseText.displayMedium, 42, spacing: -1.2),
      displaySmall: displayStyle(baseText.displaySmall, 32, spacing: -0.8),
      headlineLarge: displayStyle(baseText.headlineLarge, 28, spacing: -0.6),
      headlineMedium: displayStyle(baseText.headlineMedium, 24, spacing: -0.4),
      headlineSmall: displayStyle(baseText.headlineSmall, 20, spacing: -0.2),
      titleLarge: (baseText.titleLarge ?? const TextStyle()).copyWith(
        fontFamily: 'Segoe UI',
        fontFamilyFallback: _bodyFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: onSurface,
      ),
      titleMedium: (baseText.titleMedium ?? const TextStyle()).copyWith(
        fontFamily: 'Segoe UI',
        fontFamilyFallback: _bodyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: onSurface,
      ),
      titleSmall: (baseText.titleSmall ?? const TextStyle()).copyWith(
        fontFamily: 'Segoe UI',
        fontFamilyFallback: _bodyFallback,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: onSurface,
      ),
      bodyLarge: bodyStyle(baseText.bodyLarge, 15),
      bodyMedium: bodyStyle(baseText.bodyMedium, 14),
      bodySmall: bodyStyle(baseText.bodySmall, 13, height: 1.4),
      labelLarge: labelStyle(
        baseText.labelLarge,
        13,
        letterSpacing: 0.2,
        color: onSurface,
      ),
      labelMedium: labelStyle(baseText.labelMedium, 11, letterSpacing: 0.6),
      labelSmall: labelStyle(baseText.labelSmall, 10, letterSpacing: 1.2),
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: 'Segoe UI',
      fontFamilyFallback: _bodyFallback,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: onSurface, size: 20),
      focusColor: primary.withValues(alpha: 0.18),
      hoverColor: primary.withValues(alpha: 0.07),
      // 页面背景透明，桌面端自定义切换动画；系统动画交给 ResponsiveScaffold。
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: _InstantPageTransitionsBuilder(),
          TargetPlatform.linux: _InstantPageTransitionsBuilder(),
          TargetPlatform.macOS: _InstantPageTransitionsBuilder(),
        },
      ),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 56,
        iconTheme: IconThemeData(color: onSurfaceVariant, size: 20),
        titleTextStyle: TextStyle(
          color: onSurface,
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        actionsIconTheme: IconThemeData(color: onSurfaceVariant, size: 20),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(panelRadius),
          side: BorderSide(color: outline),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: onSurfaceVariant,
        labelStyle: const TextStyle(
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
          fontWeight: FontWeight.w400,
        ),
        indicatorColor: primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: primary, width: 2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineVariant,
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceAlt,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: 0.16),
        height: 68,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: 'Segoe UI',
            fontFamilyFallback: _bodyFallback,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
            color: onSurface,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? primary : onSurfaceVariant);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceAlt,
        hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.8)),
        prefixIconColor: onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
        isDense: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: controlShape,
          textStyle: TextStyle(
            fontFamily: 'Segoe UI',
            fontFamilyFallback: _bodyFallback,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
            color: onPrimary,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: controlShape,
          textStyle: const TextStyle(
            fontFamily: 'Segoe UI',
            fontFamilyFallback: _bodyFallback,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: controlShape,
          side: BorderSide(color: outline),
          textStyle: const TextStyle(
            fontFamily: 'Segoe UI',
            fontFamilyFallback: _bodyFallback,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: onSurfaceVariant,
          highlightColor: primary.withValues(alpha: 0.12),
          shape: controlShape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 0,
        shape: controlShape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        side: BorderSide(color: outline),
        labelStyle: TextStyle(
          color: onSurface,
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(4),
        thumbColor: WidgetStatePropertyAll(
          onSurfaceVariant.withValues(alpha: 0.32),
        ),
        trackColor: WidgetStatePropertyAll(
          outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceAlt,
        contentTextStyle: TextStyle(color: onSurface, fontSize: 13),
        actionTextColor: primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tileRadius),
          side: BorderSide(color: outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(boardRadius),
          side: BorderSide(color: outline),
        ),
        titleTextStyle: TextStyle(
          color: onSurface,
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: TextStyle(
          color: onSurfaceVariant,
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
          fontSize: 14,
          height: 1.45,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(boardRadius)),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: outlineVariant,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.14),
        trackHeight: 3,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? onPrimary
                : onSurfaceVariant,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? primary
                : Colors.transparent,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: outline)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(controlRadius)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'Segoe UI',
              fontFamilyFallback: _bodyFallback,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: outlineVariant,
        circularTrackColor: outlineVariant,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: surfaceAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: outline),
        ),
        textStyle: TextStyle(
          color: onSurface,
          fontSize: 12,
          fontFamily: 'Segoe UI',
          fontFamilyFallback: _bodyFallback,
        ),
        waitDuration: const Duration(milliseconds: 450),
      ),
    );
  }
}

/// 无动画页面切换：桌面端页面透明，动画期间叠页会留下上一页残影。
class _InstantPageTransitionsBuilder extends PageTransitionsBuilder {
  const _InstantPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
