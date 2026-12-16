import 'package:material_ui/material_ui.dart';

abstract final class AdminTheme {
  static const brand = Color(0xFF0875CE);
  static const brandDark = Color(0xFF0875CE);
  static const brandActive = Color(0xFF0875CE);
  static const success = Color(0xFF007A59);
  static const brandSoft = Color(0xFFEAF4FD);
  static const canvas = Color(0xFFF2F2F4);
  static const surface = Colors.white;
  static const border = Color(0xFFD9D9DC);
  static const tableHeader = Color(0xFFE6F1FB);
  static const successSoft = Color(0xFFE5F6EC);
  static const tableHeadingHeight = 48.0;
  static const tableRowHeight = 72.0;
  static const controlHeight = 44.0;
  static const contentPadding = 24.0;
  static const fieldWidth = 320.0;
  static const sectionSpacing = 24.0;
  static const desktopBreakpoint = 900.0;
  static const compactAppBarHeight = 56.0;
  static const desktopAppBarHeight = 68.0;
  static const listSearchMaxWidth = 360.0;
  static const listPaginationReserveHeight = 48.0;
  static const pageVerticalPaddingTop = 24.0;
  static const pageVerticalPaddingBottom = 32.0;
  static const textPrimary = Color(0xFF171719);
  static const textMuted = Color(0xFF626269);
  static const destructive = Color(0xFFB42318);
  static const cornerCard = 16.0;
  static const cornerControl = 12.0;
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const formFieldSpacing = 16.0;
  static const formGroupSpacing = 24.0;

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < 600
        ? 16.0
        : width < 1200
        ? 24.0
        : 32.0;
    return EdgeInsets.fromLTRB(
      horizontal,
      pageVerticalPaddingTop,
      horizontal,
      pageVerticalPaddingBottom,
    );
  }

  static ThemeData get data => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: brand, surface: surface),
    fontFamily: 'ReadexPro',
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(fontSize: 14, height: 1.45, color: textPrimary),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: textPrimary),
      bodySmall: TextStyle(fontSize: 12, height: 1.5, color: textMuted),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.45,
        fontWeight: FontWeight.w500,
      ),
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cornerCard),
        side: const BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(cornerControl),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(cornerControl),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(cornerControl),
        borderSide: const BorderSide(color: brand, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brand,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerControl),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: brand,
        side: const BorderSide(color: border),
        minimumSize: const Size(64, 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerControl),
        ),
      ),
    ),
  );
}
