import 'package:flutter/material.dart';
import 'package:home_management_app/core/theme/colors.dart';

class AppRadii {
  AppRadii._();

  static const double small = 12;
  static const double medium = 16;
  static const double large = 20;
  static const double extraLarge = 24;
  static const double pill = 999;

  static const Radius largeRadius = Radius.circular(large);
  static const Radius extraLargeRadius = Radius.circular(extraLarge);

  static BorderRadius get smallBorder => BorderRadius.circular(small);
  static BorderRadius get mediumBorder => BorderRadius.circular(medium);
  static BorderRadius get largeBorder => BorderRadius.circular(large);
  static BorderRadius get extraLargeBorder => BorderRadius.circular(extraLarge);
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
  static BorderRadius get topSheetBorder => const BorderRadius.vertical(
    top: extraLargeRadius,
  );
}

class AppDurations {
  AppDurations._();

  static const Duration quick = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration emphasized = Duration(milliseconds: 320);
  static const Duration leisurely = Duration(milliseconds: 420);
}

class AppCurves {
  AppCurves._();

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve decelerate = Curves.easeOutQuart;
  static const Curve accelerate = Curves.easeInCubic;
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get soft => [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.05),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.03),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get floating => [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.04),
      blurRadius: 8,
      offset: const Offset(0, 3),
    ),
  ];
}
