import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_management_app/core/theme/colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String headlineFont = 'Newsreader';
  static const String bodyFont = 'PlusJakartaSans';

  static List<String> get headlineFontFallback => [
    headlineFont,
    GoogleFonts.notoSerifSc().fontFamily!,
    'serif',
  ];

  static List<String> get bodyFontFallback => [
    bodyFont,
    GoogleFonts.notoSansSc().fontFamily!,
    'sans-serif',
  ];

  static const TextStyle displayLarge = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 700), FontVariation('opsz', 48)],
    fontSize: 57,
    height: 1.12,
    letterSpacing: -0.25,
    color: AppColors.onSurface,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 600), FontVariation('opsz', 48)],
    fontSize: 45,
    height: 1.16,
    color: AppColors.onSurface,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 600), FontVariation('opsz', 36)],
    fontSize: 36,
    height: 1.22,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 600), FontVariation('opsz', 32)],
    fontSize: 32,
    height: 1.25,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 600), FontVariation('opsz', 28)],
    fontSize: 28,
    height: 1.29,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 600), FontVariation('opsz', 24)],
    fontSize: 24,
    height: 1.33,
    color: AppColors.onSurface,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 500), FontVariation('opsz', 22)],
    fontSize: 22,
    height: 1.27,
    color: AppColors.onSurface,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 500), FontVariation('opsz', 16)],
    fontSize: 16,
    height: 1.50,
    letterSpacing: 0.15,
    color: AppColors.onSurface,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: headlineFont,
    fontFamilyFallback: ['Noto Serif SC', 'serif'],
    fontVariations: [FontVariation('wght', 500), FontVariation('opsz', 14)],
    fontSize: 14,
    height: 1.43,
    letterSpacing: 0.10,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: ['Noto Sans SC', 'sans-serif'],
    fontVariations: [FontVariation('wght', 400)],
    fontSize: 16,
    height: 1.50,
    letterSpacing: 0.50,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: ['Noto Sans SC', 'sans-serif'],
    fontVariations: [FontVariation('wght', 400)],
    fontSize: 14,
    height: 1.43,
    letterSpacing: 0.25,
    color: AppColors.onSurface,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: ['Noto Sans SC', 'sans-serif'],
    fontVariations: [FontVariation('wght', 400)],
    fontSize: 12,
    height: 1.33,
    letterSpacing: 0.40,
    color: AppColors.onSurface,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: ['Noto Sans SC', 'sans-serif'],
    fontVariations: [FontVariation('wght', 600)],
    fontSize: 14,
    height: 1.43,
    letterSpacing: 0.10,
    color: AppColors.onSurface,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: ['Noto Sans SC', 'sans-serif'],
    fontVariations: [FontVariation('wght', 600)],
    fontSize: 12,
    height: 1.33,
    letterSpacing: 0.50,
    color: AppColors.onSurface,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: ['Noto Sans SC', 'sans-serif'],
    fontVariations: [FontVariation('wght', 600)],
    fontSize: 11,
    height: 1.45,
    letterSpacing: 0.50,
    color: AppColors.onSurface,
  );
}
