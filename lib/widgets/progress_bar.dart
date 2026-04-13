import 'package:flutter/material.dart';
import 'package:home_management_app/core/theme/colors.dart';

class AppProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.backgroundColor,
  });

  /// Returns the solid color (gradient end) for a given value.
  /// Useful for matching text color to progress bar state.
  static Color getColorForValue(double value) {
    if (value > 0.5) return AppColors.progressGoodEnd;
    if (value > 0.25) return AppColors.progressWarningEnd;
    return AppColors.progressCriticalEnd;
  }

  LinearGradient _getGradient() {
    if (color != null) {
      return LinearGradient(
        colors: [color!.withValues(alpha: 0.7), color!],
      );
    }
    if (value > 0.5) {
      return const LinearGradient(
        colors: [AppColors.progressGoodStart, AppColors.progressGoodEnd],
      );
    }
    if (value > 0.25) {
      return const LinearGradient(
        colors: [AppColors.progressWarningStart, AppColors.progressWarningEnd],
      );
    }
    return const LinearGradient(
      colors: [AppColors.progressCriticalStart, AppColors.progressCriticalEnd],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: _getGradient(),
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    );
  }
}
