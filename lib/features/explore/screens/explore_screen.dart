import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';

class _ExploreCategory {
  final String key;
  final IconData icon;
  final Color accentColor;
  final double bookmarkLeftPercent;

  const _ExploreCategory({
    required this.key,
    required this.icon,
    required this.accentColor,
    required this.bookmarkLeftPercent,
  });
}

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with SingleTickerProviderStateMixin {
  int _activeIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _animation;

  static const _categories = [
    _ExploreCategory(
      key: 'Culinary',
      icon: Icons.bakery_dining,
      accentColor: AppColors.primary,
      bookmarkLeftPercent: 0.04,
    ),
    _ExploreCategory(
      key: 'Wardrobe',
      icon: Icons.dry_cleaning,
      accentColor: AppColors.secondary,
      bookmarkLeftPercent: 0.26,
    ),
    _ExploreCategory(
      key: 'Medicine',
      icon: Icons.medication,
      accentColor: AppColors.tertiary,
      bookmarkLeftPercent: 0.48,
    ),
    _ExploreCategory(
      key: 'Household',
      icon: Icons.shelves,
      accentColor: AppColors.primaryContainer,
      bookmarkLeftPercent: 0.70,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _goToPrevious() {
    if (_activeIndex > 0) {
      setState(() => _activeIndex--);
      _animationController.forward(from: 0);
    }
  }

  void _goToNext() {
    if (_activeIndex < _categories.length - 1) {
      setState(() => _activeIndex++);
      _animationController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book, color: AppColors.primary, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        s.exploreTitle,
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 16,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cardHeight = constraints.maxHeight * 0.72;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 88, 24, 8),
                    child: GestureDetector(
                      onTapDown: (details) {
                        final dx = details.localPosition.dx;
                        final width = constraints.maxWidth - 48;
                        if (dx < width / 2) {
                          _goToPrevious();
                        } else {
                          _goToNext();
                        }
                      },
                      child: Stack(children: _buildStackedCards(cardHeight, s)),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      s.exploreQuickFilter,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _FilterChip(label: s.exploreAllArtifacts, selected: true),
                  _FilterChip(label: s.exploreRecentlyScanned),
                  _FilterChip(label: s.exploreFragile),
                  _FilterChip(label: s.exploreUncategorized),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStackedCards(double cardHeight, S s) {
    final cards = <Widget>[];

    for (int i = _categories.length - 1; i >= 0; i--) {
      final category = _categories[i];
      final distanceFromActive = i - _activeIndex;

      if (distanceFromActive < 0) continue;

      final translateY = -distanceFromActive * 12.0;
      final scale = 1.0 - (distanceFromActive * 0.03);
      final opacity = 1.0 - (distanceFromActive * 0.2);

      cards.add(
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final animScale = distanceFromActive == 1
                ? scale + (1.0 - scale) * _animation.value
                : scale;
            final animOpacity = distanceFromActive == 1
                ? opacity + (1.0 - opacity) * _animation.value
                : opacity;
            final animTranslateY = distanceFromActive == 1
                ? translateY + (-translateY) * _animation.value
                : translateY;

            return Opacity(
              opacity: animOpacity.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, animTranslateY),
                child: Transform.scale(
                  scale: animScale.clamp(0.85, 1.0),
                  child: child,
                ),
              ),
            );
          },
          child: _StackedCard(
            title: s.exploreCategoryTitle(category.key),
            subtitle: s.exploreCategorySubtitle(category.key),
            volume: s.exploreVolume(i + 1, i + 1),
            openLabel: s.exploreOpenArchive,
            icon: category.icon,
            accentColor: category.accentColor,
            bookmarkLeftPercent: category.bookmarkLeftPercent,
            isFront: distanceFromActive == 0,
            cardHeight: cardHeight,
            onTap: () {
              if (distanceFromActive == 0) {
                context.go(AppRoutes.inventory);
              }
            },
          ),
        ),
      );
    }

    return cards;
  }
}

class _StackedCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String volume;
  final String openLabel;
  final IconData icon;
  final Color accentColor;
  final double bookmarkLeftPercent;
  final bool isFront;
  final double cardHeight;
  final VoidCallback onTap;

  const _StackedCard({
    required this.title,
    required this.subtitle,
    required this.volume,
    required this.openLabel,
    required this.icon,
    required this.accentColor,
    required this.bookmarkLeftPercent,
    required this.isFront,
    required this.cardHeight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final bookmarkWidth = cardWidth * 0.25;
        final bookmarkHeight = 40.0;
        final bookmarkLeft = cardWidth * bookmarkLeftPercent;

        return SizedBox(
          height: cardHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -bookmarkHeight + 8,
                left: bookmarkLeft,
                child: Container(
                  width: bookmarkWidth,
                  height: bookmarkHeight,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                    border: Border(
                      top: BorderSide(
                        color: AppColors.outlineVariant.withValues(alpha: 0.2),
                        width: 1,
                      ),
                      left: BorderSide(
                        color: AppColors.outlineVariant.withValues(alpha: 0.2),
                        width: 1,
                      ),
                      right: BorderSide(
                        color: AppColors.outlineVariant.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: isFront ? 16 : 12,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.outlineVariant.withValues(
                        alpha: isFront ? 0.3 : 0.1,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.1),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        Container(
                          color: accentColor.withValues(alpha: 0.05),
                          child: Center(
                            child: Icon(
                              icon,
                              size: 100,
                              color: accentColor.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppColors.primary.withValues(alpha: 0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  volume,
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontFamilyFallback:
                                        AppTextStyles.bodyFontFallback,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2,
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.headlineFont,
                                    fontFamilyFallback:
                                        AppTextStyles.headlineFontFallback,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onPrimary,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: onTap,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.surface,
                                      foregroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          openLabel,
                                          style: TextStyle(
                                            fontFamily: AppTextStyles.bodyFont,
                                            fontFamilyFallback:
                                                AppTextStyles.bodyFontFallback,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _FilterChip({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.secondaryFixed
            : AppColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTextStyles.bodyFont,
          fontFamilyFallback: AppTextStyles.bodyFontFallback,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: selected
              ? AppColors.onSecondaryFixedVariant
              : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
