import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/statistics_provider.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final allItems = ref.watch(allItemsProvider);
    final statistics = ref.watch(inventoryStatisticsProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.profile);
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.statsTitle,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback:
                            AppTextStyles.headlineFontFallback,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _BentoCard(
                        label: s.statsMonthlySpend,
                        value: statistics.when(
                          data: (value) => _formatCurrency(value.monthlySpend),
                          loading: () => s.dashPlaceholder,
                          error: (error, stackTrace) => s.dashPlaceholder,
                        ),
                        icon: Icons.payments_outlined,
                        accentColor: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BentoCard(
                        label: s.statsTotalItems,
                        value: statistics.when(
                          data: (value) => value.totalItems.toString(),
                          loading: () => (allItems.value?.length ?? 0).toString(),
                          error: (error, stackTrace) => (allItems.value?.length ?? 0).toString(),
                        ),
                        icon: Icons.inventory_2_outlined,
                        accentColor: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: statistics.when(
                  data: (value) => Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CustomPaint(
                                painter: _CircularProgressPainter(
                                  progress: value.wasteReductionRate,
                                  color: AppColors.secondary,
                                  backgroundColor:
                                      AppColors.surfaceContainerHighest,
                                  strokeWidth: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.statsWasteReduction,
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${(value.wasteReductionRate * 100).round()}%',
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.headlineFont,
                                      fontFamilyFallback:
                                          AppTextStyles.headlineFontFallback,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${value.protectedItemsThisMonth} ${s.shoppingArchivedThisMonth}',
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 12,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        right: 24,
                        child: Icon(
                          Icons.eco_outlined,
                          size: 64,
                          color: AppColors.secondary.withValues(alpha: 0.06),
                        ),
                      ),
                    ],
                  ),
                  loading: () => const SizedBox(height: 168),
                  error: (error, stackTrace) => const SizedBox(height: 168),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Text(
                  s.statsMonthlyTrends,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: AppTextStyles.headlineFontFallback,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Container(
                  height: 180,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: statistics.when(
                    data: (value) => CustomPaint(
                      painter: _TrendChartPainter(
                        points: value.monthlyTrend,
                        monthLabels: value.monthlyTrend
                            .map((point) => s.monthName(point.month))
                            .toList(),
                      ),
                      size: const Size(double.infinity, 148),
                    ),
                    loading: () => const SizedBox.expand(),
                    error: (error, stackTrace) => const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Text(
                  s.statsCategoryUtilization,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: AppTextStyles.headlineFontFallback,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              sliver: SliverToBoxAdapter(
                child: statistics.when(
                  data: (value) {
                    final bars = _buildCategoryBars(value, s);
                    return Column(
                      children: [
                        for (int i = 0; i < bars.length; i++) ...[
                          bars[i],
                          if (i < bars.length - 1) const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (error, stackTrace) => const SizedBox.shrink(),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryFixed.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.tertiaryFixed,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.tertiary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s.statsEfficiencyLeakage,
                            style: TextStyle(
                              fontFamily: AppTextStyles.headlineFont,
                              fontFamilyFallback:
                                  AppTextStyles.headlineFontFallback,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                              color: AppColors.tertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _LeakageStat(
                              label: s.statsExpiredItems,
                              value: statistics.when(
                                data: (value) => value.expiredItems.toString(),
                                loading: () => '0',
                                error: (error, stackTrace) => '0',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _LeakageStat(
                              label: s.statsMoneyLost,
                              value: statistics.when(
                                data: (value) => _formatCurrency(value.moneyLost),
                                loading: () => s.dashPlaceholder,
                                error: (error, stackTrace) => s.dashPlaceholder,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () {
                          context.go(AppRoutes.inventory);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.tertiary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              s.detailViewFullLedger,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                                color: AppColors.onTertiary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.statsRecommendation,
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      statistics.when(
                        data: (value) => Row(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: _categoryColor(value.recommendationCategoryKey)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _categoryIcon(value.recommendationCategoryKey),
                                size: 32,
                                color: _categoryColor(value.recommendationCategoryKey),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _recommendationTitle(value.recommendationCategoryKey, s),
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.headlineFont,
                                      fontFamilyFallback:
                                          AppTextStyles.headlineFontFallback,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _recommendationText(value, s),
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 12,
                                      color: AppColors.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        loading: () => const SizedBox(height: 80),
                        error: (error, stackTrace) => const SizedBox(height: 80),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () {
                          final stats = statistics.valueOrNull;
                          if (stats == null) return;
                          final message = _buildRecommendationAction(stats, s);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(message),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              s.statsRecommendationAction,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _BentoCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: accentColor),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _CategoryBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AppProgressBar(value: value.clamp(0.0, 1.0), color: color, height: 8),
      ],
    );
  }
}

class _LeakageStat extends StatelessWidget {
  final String label;
  final String value;

  const _LeakageStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2,
      3.14159 * 2 * progress,
      false,
      fgPaint,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${(progress * 100).toInt()}%',
        style: TextStyle(
          fontFamily: AppTextStyles.headlineFont,
          fontFamilyFallback: AppTextStyles.headlineFontFallback,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _TrendChartPainter extends CustomPainter {
  final List<MonthlySpendPoint> points;
  final List<String> monthLabels;

  _TrendChartPainter({required this.points, required this.monthLabels});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const chartBottomPadding = 20.0;
    final maxAmount = points
        .map((point) => point.amount)
        .fold<double>(0, (max, value) => value > max ? value : max);
    final safeMax = maxAmount <= 0 ? 1.0 : maxAmount;
    final stepX = points.length == 1 ? 0.0 : size.width / (points.length - 1);
    final chartHeight = size.height - chartBottomPadding;

    final offsets = List<Offset>.generate(points.length, (index) {
      final normalized = points[index].amount / safeMax;
      final dx = stepX * index;
      final dy = chartHeight - (chartHeight * normalized.clamp(0.0, 1.0));
      return Offset(dx, dy);
    });

    final path = Path()..moveTo(offsets[0].dx, offsets[0].dy);
    for (int i = 1; i < offsets.length; i++) {
      final prev = offsets[i - 1];
      final curr = offsets[i];
      final cpx1 = prev.dx + (curr.dx - prev.dx) / 3;
      final cpy1 = prev.dy;
      final cpx2 = curr.dx - (curr.dx - prev.dx) / 3;
      final cpy2 = curr.dy;
      path.cubicTo(cpx1, cpy1, cpx2, cpy2, curr.dx, curr.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(offsets.last.dx, chartHeight)
      ..lineTo(offsets.first.dx, chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.15),
          AppColors.primary.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartHeight));
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);

    for (final offset in offsets) {
      canvas.drawCircle(offset, 4, Paint()..color = AppColors.primary);
      canvas.drawCircle(offset, 2, Paint()..color = AppColors.surface);
    }

    for (int i = 0; i < monthLabels.length && i < offsets.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: monthLabels[i],
          style: TextStyle(
            fontFamily: AppTextStyles.bodyFont,
            fontFamilyFallback: AppTextStyles.bodyFontFallback,
            fontSize: 9,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(
        canvas,
        Offset(offsets[i].dx - tp.width / 2, size.height - tp.height),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.monthLabels != monthLabels;
  }
}

String _formatCurrency(double value) =>
    '¥${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}';

List<Widget> _buildCategoryBars(InventoryStatistics statistics, S s) {
  if (statistics.categoryShares.isEmpty) {
    return [
      _CategoryBar(label: s.statsFood, value: 0, color: AppColors.primary),
      _CategoryBar(label: s.statsMedicine, value: 0, color: AppColors.tertiary),
      _CategoryBar(label: s.statsHousehold, value: 0, color: AppColors.secondary),
    ];
  }

  return statistics.categoryShares
      .map(
        (share) => _CategoryBar(
          label: _categoryLabel(share.key, s),
          value: share.value,
          color: _categoryColor(share.key),
        ),
      )
      .toList();
}

String _categoryLabel(String key, S s) {
  switch (key) {
    case 'medicine':
      return s.statsMedicine;
    case 'household':
      return s.statsHousehold;
    case 'food':
    default:
      return s.statsFood;
  }
}

Color _categoryColor(String key) {
  switch (key) {
    case 'medicine':
      return AppColors.tertiary;
    case 'household':
      return AppColors.secondary;
    case 'food':
    default:
      return AppColors.primary;
  }
}

IconData _categoryIcon(String key) {
  switch (key) {
    case 'medicine':
      return Icons.medication_outlined;
    case 'household':
      return Icons.cleaning_services_outlined;
    case 'food':
    default:
      return Icons.restaurant_outlined;
  }
}

String _recommendationTitle(String key, S s) {
  final label = _categoryLabel(key, s);
  return s.isZh ? '关注$label库存' : 'Review $label stock';
}

String _recommendationText(InventoryStatistics statistics, S s) {
  final label = _categoryLabel(statistics.recommendationCategoryKey, s);
  if (s.isZh) {
    return '本月 $label 类目更值得重点检查；优先减少重复囤积，并及时处理临期与过期物品，可进一步降低损耗。';
  }
  return 'This month, the $label category needs the most attention. Reduce duplicate stock and handle soon-to-expire items earlier to cut waste.';
}

String _buildRecommendationAction(InventoryStatistics stats, S s) {
  if (stats.expiredItems > 0) {
    return s.isZh
        ? '有 ${stats.expiredItems} 件物品已过期，建议立即清理以释放空间。'
        : '${stats.expiredItems} item(s) expired. Consider cleaning up to free space.';
  }
  if (stats.expiringSoonItems > 0) {
    return s.isZh
        ? '有 ${stats.expiringSoonItems} 件物品即将过期，建议优先使用。'
        : '${stats.expiringSoonItems} item(s) expiring soon. Use them first.';
  }
  if (stats.lowStockItems > 0) {
    return s.isZh
        ? '有 ${stats.lowStockItems} 件物品库存不足，可加入购物清单补充。'
        : '${stats.lowStockItems} item(s) running low. Add them to your shopping list.';
  }
  return s.isZh
      ? '库存状况良好，继续保持合理的采购习惯！'
      : 'Stock levels look healthy. Keep up the good habits!';
}
