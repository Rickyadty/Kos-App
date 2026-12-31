import 'package:material_ui/material_ui.dart';

/// Bottom clearance reserved for the floating Liquid Glass navigation bar.
const double kFloatingNavBottomClearance = 86.0;

class AppColors {
  AppColors._();

  static const Color canvas = Color(0xFFEBEBEF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color jet = Color(0xFF0F0F11);
  static const Color jetLight = Color(0xFF18181B);
  static const Color jetMuted = Color(0xFF27272A);

  static const Color sand50 = Color(0xFFFCF8F4);
  static const Color sand100 = Color(0xFFF7EDE2);
  static const Color sand200 = Color(0xFFEEDAC5);
  static const Color sand300 = Color(0xFFE2B488);
  static const Color sand400 = Color(0xFFD79B64);
  static const Color sand500 = Color(0xFFC58448);

  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // Status Colors (Light defaults)
  static const Color emeraldBg = Color(0xFFD1FAE5);
  static const Color emeraldText = Color(0xFF065F46);
  static const Color emerald = Color(0xFF10B981);

  static const Color amberBg = Color(0xFFFEF3C7);
  static const Color amberText = Color(0xFF92400E);
  static const Color amber = Color(0xFFF59E0B);

  static const Color roseBg = Color(0xFFFFE4E6);
  static const Color roseText = Color(0xFF9F1239);
  static const Color rose = Color(0xFFE11D48);

  static const Color skyBg = Color(0xFFE0F2FE);
  static const Color skyText = Color(0xFF075985);
  static const Color sky = Color(0xFF0284C7);
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.emeraldBg,
    required this.emeraldText,
    required this.amberBg,
    required this.amberText,
    required this.roseBg,
    required this.roseText,
    required this.skyBg,
    required this.skyText,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color emeraldBg;
  final Color emeraldText;
  final Color amberBg;
  final Color amberText;
  final Color roseBg;
  final Color roseText;
  final Color skyBg;
  final Color skyText;

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFEBEBEF),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF8FAFC),
    surfaceMuted: Color(0xFFF1F5F9),
    border: Color(0x0D000000),
    textPrimary: Color(0xFF0F0F11),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF0F0F11),
    onAccent: Color(0xFFFFFFFF),
    emeraldBg: Color(0xFFD1FAE5),
    emeraldText: Color(0xFF065F46),
    amberBg: Color(0xFFFEF3C7),
    amberText: Color(0xFF92400E),
    roseBg: Color(0xFFFFE4E6),
    roseText: Color(0xFF9F1239),
    skyBg: Color(0xFFE0F2FE),
    skyText: Color(0xFF075985),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF09090B),
    surface: Color(0xFF141417),
    surfaceSubtle: Color(0xFF1C1C21),
    surfaceMuted: Color(0xFF26262D),
    border: Color(0x14FFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFFF8FAFC),
    onAccent: Color(0xFF0F0F11),
    emeraldBg: Color(0xFF064E3B),
    emeraldText: Color(0xFF6EE7B7),
    amberBg: Color(0xFF78350F),
    amberText: Color(0xFFFCD34D),
    roseBg: Color(0xFF881337),
    roseText: Color(0xFFFDA4AF),
    skyBg: Color(0xFF0C4A6E),
    skyText: Color(0xFF7DD3FC),
  );

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Color? emeraldBg,
    Color? emeraldText,
    Color? amberBg,
    Color? amberText,
    Color? roseBg,
    Color? roseText,
    Color? skyBg,
    Color? skyText,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      emeraldBg: emeraldBg ?? this.emeraldBg,
      emeraldText: emeraldText ?? this.emeraldText,
      amberBg: amberBg ?? this.amberBg,
      amberText: amberText ?? this.amberText,
      roseBg: roseBg ?? this.roseBg,
      roseText: roseText ?? this.roseText,
      skyBg: skyBg ?? this.skyBg,
      skyText: skyText ?? this.skyText,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      emeraldBg: Color.lerp(emeraldBg, other.emeraldBg, t)!,
      emeraldText: Color.lerp(emeraldText, other.emeraldText, t)!,
      amberBg: Color.lerp(amberBg, other.amberBg, t)!,
      amberText: Color.lerp(amberText, other.amberText, t)!,
      roseBg: Color.lerp(roseBg, other.roseBg, t)!,
      roseText: Color.lerp(roseText, other.roseText, t)!,
      skyBg: Color.lerp(skyBg, other.skyBg, t)!,
      skyText: Color.lerp(skyText, other.skyText, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  AppTheme._();

  static const PageTransitionsTheme _pageTransitionsTheme =
      PageTransitionsTheme(
    builders: {
      TargetPlatform.android: _FluidPageTransitionsBuilder(),
      TargetPlatform.iOS: _FluidPageTransitionsBuilder(),
      TargetPlatform.windows: _FluidPageTransitionsBuilder(),
      TargetPlatform.macOS: _FluidPageTransitionsBuilder(),
      TargetPlatform.linux: _FluidPageTransitionsBuilder(),
      TargetPlatform.fuchsia: _FluidPageTransitionsBuilder(),
    },
  );

  static ThemeData get lightTheme {
    final p = AppPalette.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.jet,
      brightness: Brightness.light,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: AppColors.sand500,
      onSecondary: Colors.white,
      surface: p.surface,
      onSurface: p.textPrimary,
      error: AppColors.rose,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: const [AppPalette.light],
      scaffoldBackgroundColor: p.canvas,
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: p.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textSecondary,
          backgroundColor: p.surface,
          side: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.textPrimary,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 3,
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: p.textMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.rose),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.rose, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.border,
        space: 1,
        thickness: 1,
      ),
      pageTransitionsTheme: _pageTransitionsTheme,
    );
  }

  static ThemeData get darkTheme {
    final p = AppPalette.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.sand400,
      brightness: Brightness.dark,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: AppColors.sand400,
      onSecondary: AppColors.jet,
      surface: p.surface,
      onSurface: p.textPrimary,
      error: AppColors.rose,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: const [AppPalette.dark],
      scaffoldBackgroundColor: p.canvas,
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: p.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textSecondary,
          backgroundColor: p.surfaceSubtle,
          side: BorderSide(color: p.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.textPrimary,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 3,
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceSubtle,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: p.textMuted, fontSize: 14),
        labelStyle: TextStyle(color: p.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.rose),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.rose, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.border,
        space: 1,
        thickness: 1,
      ),
      pageTransitionsTheme: _pageTransitionsTheme,
    );
  }
}

class _FluidPageTransitionsBuilder extends PageTransitionsBuilder {
  const _FluidPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
