import 'package:material_ui/material_ui.dart';

/// Brand colours.
const beeGreen = Color(0xFF7CB342);
const honeyOrange = Color(0xFFFFA726);

/// Material 3 theme that mixes bee green (primary) with honey orange
/// (tertiary, used for highlights such as streaks and "new" badges).
ThemeData buildTheme(Brightness brightness) {
  final green = ColorScheme.fromSeed(seedColor: beeGreen, brightness: brightness);
  final honey = ColorScheme.fromSeed(seedColor: honeyOrange, brightness: brightness);
  final scheme = green.copyWith(
    tertiary: honey.primary,
    onTertiary: honey.onPrimary,
    tertiaryContainer: honey.primaryContainer,
    onTertiaryContainer: honey.onPrimaryContainer,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: scheme.surfaceTint,
    ),
    cardTheme: const CardThemeData(clipBehavior: Clip.antiAlias),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Colours used to mark answer feedback consistently across the app.
extension FeedbackColors on ColorScheme {
  Color get correct => brightness == Brightness.light ? const Color(0xFF2E7D32) : const Color(0xFF81C784);
  Color get almost => brightness == Brightness.light ? const Color(0xFFE65100) : honeyOrange;
}
