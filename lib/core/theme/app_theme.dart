import 'package:material_ui/material_ui.dart';

/// App-wide Material 3 theme. All colors and text styles come from here,
/// never hardcoded inline (RoidNet standard).
/// UI locales: en/ar use the Almarai brand font; tr/es/de/fr/pt use Inter,
/// which covers Latin Extended-A (Turkish s-cedilla, dotless i, g-breve...).
String brandFontFor(String languageCode) =>
    (languageCode == 'en' || languageCode == 'ar') ? 'Almarai' : 'Inter';

/// Print-shop identity: paper, ink navy, amber.
class AppColors {
  static const Color paper = Color(0xFFFAFAF7);
  static const Color ink = Color(0xFF14213D);
  static const Color amber = Color(0xFFF59E0B);
  static const Color inkSoft = Color(0xFF5A6274);
  static const Color night = Color(0xFF0F1623);
  static const Color nightText = Color(0xFFEDEAE0);
}

ThemeData appTheme(
  Brightness brightness,
  Color seedColor, {
  bool arabic = false,
  String fontFamily = 'Almarai',
}) {
  final light = brightness == Brightness.light;
  var scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  scheme = light
      ? scheme.copyWith(
          primary: AppColors.ink,
          onPrimary: Colors.white,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.inkSoft,
          secondary: AppColors.amber,
          onSecondary: AppColors.ink,
          surface: AppColors.paper,
        )
      : scheme.copyWith(
          surface: AppColors.night,
          onSurface: AppColors.nightText,
          secondary: AppColors.amber,
          onSecondary: AppColors.night,
        );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  // Bundled OFL brand fonts (Almarai for en/ar, Inter for Latin Extended).
  final textTheme = base.textTheme.apply(fontFamily: fontFamily);

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: scheme.surfaceTint,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      isDense: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      // Small, tight labels so every tab stays on one line (5 tabs).
      labelPadding: EdgeInsets.zero,
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 10,
          letterSpacing: 0,
        ),
      ),
    ),
  );
}
