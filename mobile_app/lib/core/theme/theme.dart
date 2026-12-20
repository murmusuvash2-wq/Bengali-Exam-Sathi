import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified design tokens from DESIGN.md for Bengali Exam Sathi.
/// Simple, high-legibility Noto Sans Bengali for exam questions + Outfit/Plus Jakarta Sans for UI.
class AppColors {
  AppColors._();

  // Light Palette
  static const Color scholarCanvas = Color(0xFFF7F8FA);
  static const Color purePaper = Color(0xFFFFFFFF);
  static const Color charcoalInk = Color(0xFF141824);
  static const Color slateMuted = Color(0xFF5C6476);
  static const Color whisperHairline = Color(0xFFE3E7F0);

  // Dark Palette
  static const Color darkCanvas = Color(0xFF0F1420);
  static const Color darkCard = Color(0xFF182032);
  static const Color darkInk = Color(0xFFE8ECF4);
  static const Color darkMuted = Color(0xFF9AA5BC);
  static const Color darkBorder = Color(0xFF283248);

  // Brand & Semantic
  static const Color bengalIndigo = Color(0xFF1E3A8A);
  static const Color indigoSoftTint = Color(0xFFE8EEFF);
  static const Color saffronAccent = Color(0xFFD97706);
  static const Color saffronSoftTint = Color(0xFFFFF4E5);

  static const Color correctGreen = Color(0xFF15803D);
  static const Color correctTint = Color(0xFFDCFCE7);
  static const Color wrongCrimson = Color(0xFFB91C1C);
  static const Color wrongTint = Color(0xFFFEE2E2);
  static const Color reviewAmber = Color(0xFFB45309);
  static const Color reviewTint = Color(0xFFFEF3C7);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color indigoTintFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF1D2842) : indigoSoftTint;

  static Color saffronTintFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF2D2315) : saffronSoftTint;

  static Color correctTintFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF123020) : correctTint;

  static Color wrongTintFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF33181A) : wrongTint;

  static Color inkFor(BuildContext context) =>
      isDark(context) ? darkInk : charcoalInk;

  static Color mutedFor(BuildContext context) =>
      isDark(context) ? darkMuted : slateMuted;

  static Color borderFor(BuildContext context) =>
      isDark(context) ? darkBorder : whisperHairline;

  static Color primaryFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF8AB4FF) : bengalIndigo;

  static Color amberFor(BuildContext context) =>
      isDark(context) ? const Color(0xFFFBBF24) : reviewAmber;

  static Color correctFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF4ADE80) : correctGreen;

  static Color wrongFor(BuildContext context) =>
      isDark(context) ? const Color(0xFFF87171) : wrongCrimson;
}

class AppTheme {
  AppTheme._();

  static List<String>? get _bnFallback {
    final bn = GoogleFonts.notoSansBengali().fontFamily;
    return bn != null ? <String>[bn] : null;
  }

  static TextTheme _buildTextTheme(TextTheme base, Color ink, Color muted) {
    final bengaliBase = GoogleFonts.notoSansBengaliTextTheme(base);
    final fallback = _bnFallback;
    return bengaliBase.copyWith(
      headlineLarge: GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.35,
      ).copyWith(fontFamilyFallback: fallback),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.35,
      ).copyWith(fontFamilyFallback: fallback),
      titleLarge: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.35,
      ).copyWith(fontFamilyFallback: fallback),
      titleMedium: GoogleFonts.notoSansBengali(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.5,
      ),
      bodyLarge: GoogleFonts.notoSansBengali(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.notoSansBengali(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        color: muted,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.4,
      ).copyWith(fontFamilyFallback: fallback),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
        height: 1.4,
      ).copyWith(fontFamilyFallback: fallback),
    );
  }

  static TextStyle monoStyle({
    double size = 14,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final fallback = _bnFallback;
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.scholarCanvas,
      colorScheme: const ColorScheme.light(
        primary: AppColors.bengalIndigo,
        secondary: AppColors.saffronAccent,
        surface: AppColors.purePaper,
        error: AppColors.wrongCrimson,
        onPrimary: Colors.white,
        onSurface: AppColors.charcoalInk,
      ),
      textTheme: _buildTextTheme(
        base.textTheme,
        AppColors.charcoalInk,
        AppColors.slateMuted,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.scholarCanvas,
        foregroundColor: AppColors.charcoalInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoalInk,
          height: 1.35,
        ).copyWith(fontFamilyFallback: fallback),
      ),
      cardTheme: CardThemeData(
        color: AppColors.purePaper,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.whisperHairline, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.purePaper,
        indicatorColor: AppColors.indigoSoftTint,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(
            color: active ? AppColors.bengalIndigo : AppColors.slateMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.bengalIndigo : AppColors.slateMuted,
            height: 1.3,
          ).copyWith(fontFamilyFallback: fallback);
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.purePaper,
        selectedColor: AppColors.bengalIndigo,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: const BorderSide(color: AppColors.whisperHairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.charcoalInk,
          height: 1.35,
        ).copyWith(fontFamilyFallback: fallback),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.35,
        ).copyWith(fontFamilyFallback: fallback),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.bengalIndigo,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ).copyWith(fontFamilyFallback: fallback),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.indigoSoftTint,
          foregroundColor: AppColors.bengalIndigo,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ).copyWith(fontFamilyFallback: fallback),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.bengalIndigo,
          backgroundColor: AppColors.indigoSoftTint.withValues(alpha: 0.45),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: AppColors.bengalIndigo.withValues(alpha: 0.22)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ).copyWith(fontFamilyFallback: fallback),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.purePaper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.whisperHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.whisperHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.bengalIndigo, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    final fallback = _bnFallback;
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkCanvas,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF4F74E8),
        secondary: AppColors.saffronAccent,
        surface: AppColors.darkCard,
        error: Color(0xFFEF4444),
        onPrimary: Colors.white,
        onSurface: AppColors.darkInk,
      ),
      textTheme: _buildTextTheme(
        base.textTheme,
        AppColors.darkInk,
        AppColors.darkMuted,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkCanvas,
        foregroundColor: AppColors.darkInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.darkInk,
          height: 1.35,
        ).copyWith(fontFamilyFallback: fallback),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkCard,
        indicatorColor: const Color(0xFF283A6B),
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(
            color: active ? Colors.white : AppColors.darkMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? Colors.white : AppColors.darkMuted,
            height: 1.3,
          ).copyWith(fontFamilyFallback: fallback);
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkCard,
        selectedColor: const Color(0xFF3B5BDB),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.darkInk,
          height: 1.35,
        ).copyWith(fontFamilyFallback: fallback),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.35,
        ).copyWith(fontFamilyFallback: fallback),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B5BDB),
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ).copyWith(fontFamilyFallback: fallback),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF1D2842),
          foregroundColor: const Color(0xFF8AB4FF),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ).copyWith(fontFamilyFallback: fallback),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF8AB4FF),
          backgroundColor: const Color(0xFF1D2842).withValues(alpha: 0.7),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: const BorderSide(color: AppColors.darkBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ).copyWith(fontFamilyFallback: fallback),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
    );
  }
}
