/// Premium dark theme configuration for the Logbook KKN app.
///
/// Provides a stunning, futuristic UI theme with:
/// - Deep navy/indigo dark mode base
/// - Glassmorphism card effects
/// - Neon glow accents
/// - Gradient decorations
/// - Google Fonts (Outfit for headings, Inter for body)
/// - Smooth page transitions
library;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central theme class providing all visual styling for the app.
///
/// Usage:
/// ```dart
/// MaterialApp(
///   theme: AppTheme.darkTheme,
///   // ...
/// );
/// ```
class AppTheme {
  // Prevent instantiation
  AppTheme._();

  // ─── Color Palette ───────────────────────────────────────────────────

  /// Primary background – deep space navy
  static const Color backgroundDark = Color(0xFF0A0E21);

  /// Secondary background – slightly lighter navy for cards/surfaces
  static const Color surfaceDark = Color(0xFF1A1F3D);

  /// Card/elevated surface color
  static const Color cardDark = Color(0xFF1E2444);

  /// Subtle border color for glassmorphism
  static const Color borderSubtle = Color(0x33FFFFFF);

  /// Primary accent – vivid teal
  static const Color accentTeal = Color(0xFF00D9B5);

  /// Secondary accent – electric cyan
  static const Color accentCyan = Color(0xFF00BCD4);

  /// Tertiary accent – soft indigo
  static const Color accentIndigo = Color(0xFF5C6BC0);

  /// Error/danger red
  static const Color errorRed = Color(0xFFFF5252);

  /// Warning amber
  static const Color warningAmber = Color(0xFFFFAB40);

  /// Success green
  static const Color successGreen = Color(0xFF69F0AE);

  /// Text primary – near-white
  static const Color textPrimary = Color(0xFFF5F5F5);

  /// Text secondary – muted silver
  static const Color textSecondary = Color(0xFFB0BEC5);

  /// Text disabled – dim grey
  static const Color textDisabled = Color(0xFF616E7C);

  /// Gradient start color
  static const Color gradientStart = Color(0xFF00D9B5);

  /// Gradient end color
  static const Color gradientEnd = Color(0xFF00BCD4);

  // ─── Gradient Definitions ────────────────────────────────────────────

  /// Primary teal-to-cyan gradient used across buttons, FABs, and accents.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Subtle background gradient for full-screen surfaces.
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [backgroundDark, Color(0xFF0F1332)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Dark Theme ──────────────────────────────────────────────────────

  /// The main [ThemeData] for the app. Apply via `MaterialApp.theme`.
  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundDark,
      primaryColor: accentTeal,
      colorScheme: const ColorScheme.dark(
        primary: accentTeal,
        secondary: accentCyan,
        tertiary: accentIndigo,
        surface: surfaceDark,
        error: errorRed,
        onPrimary: backgroundDark,
        onSecondary: backgroundDark,
        onSurface: textPrimary,
        onError: Colors.white,
      ),

      // ── Text Theme ─────────────────────────────────────────────────
      textTheme: _buildTextTheme(baseTextTheme),

      // ── AppBar ──────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: 0.5,
        ),
        iconTheme: const IconThemeData(color: textPrimary, size: 24),
      ),

      // ── Card ────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),

      // ── Elevated Button ─────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: backgroundDark,
          backgroundColor: accentTeal,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // ── Outlined Button ─────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentTeal,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: accentTeal, width: 1.5),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // ── Text Button ─────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentTeal,
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── Input Decoration ────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accentTeal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
        labelStyle: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: GoogleFonts.inter(
          color: textDisabled,
          fontSize: 14,
        ),
        errorStyle: GoogleFonts.inter(
          color: errorRed,
          fontSize: 12,
        ),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
      ),

      // ── Floating Action Button ──────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentTeal,
        foregroundColor: backgroundDark,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        extendedTextStyle: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),

      // ── Bottom Navigation Bar ───────────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceDark,
        selectedItemColor: accentTeal,
        unselectedItemColor: textDisabled,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // ── Navigation Bar (Material 3) ────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceDark,
        indicatorColor: accentTeal.withValues(alpha: 0.15),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: accentTeal,
            );
          }
          return GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: textDisabled,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: accentTeal, size: 24);
          }
          return const IconThemeData(color: textDisabled, size: 24);
        }),
      ),

      // ── Dialog ──────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceDark,
        elevation: 24,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderSubtle),
        ),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textSecondary,
          height: 1.6,
        ),
      ),

      // ── Bottom Sheet ────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceDark,
        modalBackgroundColor: surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      // ── Snack Bar ───────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardDark,
        contentTextStyle: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderSubtle),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      // ── Divider ─────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: borderSubtle,
        thickness: 1,
        space: 1,
      ),

      // ── Chip ────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: surfaceDark,
        selectedColor: accentTeal.withValues(alpha: 0.2),
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        side: const BorderSide(color: borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // ── Page Transitions ────────────────────────────────────────────
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  // ─── Text Theme Builder ──────────────────────────────────────────────

  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      // Display styles – Outfit, bold headings
      displayLarge: GoogleFonts.outfit(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.25,
      ),
      displayMedium: GoogleFonts.outfit(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      displaySmall: GoogleFonts.outfit(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),

      // Headline styles – Outfit
      headlineLarge: GoogleFonts.outfit(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      headlineSmall: GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),

      // Title styles – Outfit
      titleLarge: GoogleFonts.outfit(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0.15,
      ),
      titleMedium: GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0.15,
      ),
      titleSmall: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0.1,
      ),

      // Body styles – Inter, readable body text
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        height: 1.4,
      ),

      // Label styles – Inter
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0.5,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textSecondary,
        letterSpacing: 0.5,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: textDisabled,
        letterSpacing: 0.5,
      ),
    );
  }

  // ─── Glassmorphism Helper ────────────────────────────────────────────

  /// Returns a [BoxDecoration] with a frosted-glass effect.
  ///
  /// Combine with [ClipRRect] + [BackdropFilter] for full blur:
  /// ```dart
  /// ClipRRect(
  ///   borderRadius: BorderRadius.circular(20),
  ///   child: BackdropFilter(
  ///     filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
  ///     child: Container(
  ///       decoration: AppTheme.glassmorphicDecoration(),
  ///       child: // ...
  ///     ),
  ///   ),
  /// );
  /// ```
  static BoxDecoration glassmorphicDecoration({
    double borderRadius = 20,
    Color? backgroundColor,
    double backgroundOpacity = 0.12,
    double borderOpacity = 0.15,
  }) {
    return BoxDecoration(
      color: (backgroundColor ?? Colors.white)
          .withValues(alpha: backgroundOpacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withValues(alpha: borderOpacity),
        width: 1.5,
      ),
    );
  }

  /// Wraps a child widget in a full glassmorphic container with backdrop blur.
  ///
  /// Convenience method so callers don't need to assemble
  /// [ClipRRect] + [BackdropFilter] + [Container] manually.
  static Widget glassmorphicContainer({
    required Widget child,
    double borderRadius = 20,
    double blurSigma = 15,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: glassmorphicDecoration(borderRadius: borderRadius),
            child: child,
          ),
        ),
      ),
    );
  }

  // ─── Neon Glow Effect ────────────────────────────────────────────────

  /// Returns a list of [BoxShadow] that creates a neon glow effect.
  ///
  /// ```dart
  /// Container(
  ///   decoration: BoxDecoration(
  ///     boxShadow: AppTheme.neonGlow(color: AppTheme.accentTeal),
  ///   ),
  /// );
  /// ```
  static List<BoxShadow> neonGlow({
    Color color = accentTeal,
    double intensity = 1.0,
    double spreadRadius = 1,
    double blurRadius = 20,
  }) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.3 * intensity),
        blurRadius: blurRadius * 0.5,
        spreadRadius: spreadRadius * 0.5,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.15 * intensity),
        blurRadius: blurRadius,
        spreadRadius: spreadRadius,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.05 * intensity),
        blurRadius: blurRadius * 2,
        spreadRadius: spreadRadius * 2,
      ),
    ];
  }

  // ─── Gradient Decoration ─────────────────────────────────────────────

  /// Returns a [BoxDecoration] with a linear gradient and rounded corners.
  ///
  /// Defaults to the primary teal-cyan gradient if no [colors] are provided.
  static BoxDecoration gradientDecoration({
    List<Color>? colors,
    double borderRadius = 16,
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
    List<BoxShadow>? boxShadow,
  }) {
    final gradientColors = colors ?? [gradientStart, gradientEnd];

    return BoxDecoration(
      gradient: LinearGradient(
        colors: gradientColors,
        begin: begin,
        end: end,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: boxShadow ??
          [
            BoxShadow(
              color: gradientColors.first.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
    );
  }

  // ─── Shimmer / Skeleton Loading Colors ───────────────────────────────

  /// Base color for shimmer/skeleton loading animations.
  static const Color shimmerBase = Color(0xFF1E2444);

  /// Highlight color for shimmer/skeleton loading animations.
  static const Color shimmerHighlight = Color(0xFF2A3158);
}
