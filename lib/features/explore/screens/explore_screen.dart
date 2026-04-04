import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';

class _ExploreCategory {
  final String title;
  final String subtitle;
  final String volume;
  final IconData icon;
  final Color accentColor;
  final double bookmarkLeftPercent;

  const _ExploreCategory({
    required this.title,
    required this.subtitle,
    required this.volume,
    required this.icon,
    required this.accentColor,
    required this.bookmarkLeftPercent,
  });
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  int _activeIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _animation;

  static const _categories = [
    _ExploreCategory(
      title: 'Culinary',
      subtitle: 'The Taste of Sunday Mornings',
      volume: 'Volume I — Section 01',
      icon: Icons.bakery_dining,
      accentColor: AppColors.primary,
      bookmarkLeftPercent: 0.04,
    ),
    _ExploreCategory(
      title: 'Wardrobe',
      subtitle: 'Your Personal Style Archive',
      volume: 'Volume II — Section 02',
      icon: Icons.dry_cleaning,
      accentColor: AppColors.secondary,
      bookmarkLeftPercent: 0.26,
    ),
    _ExploreCategory(
      title: 'Medicine',
      subtitle: 'Health & Wellness Cabinet',
      volume: 'Volume III — Section 03',
      icon: Icons.medication,
      accentColor: AppColors.tertiary,
      bookmarkLeftPercent: 0.48,
    ),
    _ExploreCategory(
      title: 'Household',
      subtitle: 'Home Essentials & Care',
      volume: 'Volume IV — Section 04',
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
                      const Text(
                        'The Heirloom Archive',
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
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
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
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
                      child: Stack(
                        children: _buildStackedCards(cardHeight),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Quick Filter:',
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _FilterChip(label: 'All Artifacts', selected: true),
                  _FilterChip(label: 'Recently Scanned'),
                  _FilterChip(label: 'Fragile'),
                  _FilterChip(label: 'Uncategorized'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStackedCards(double cardHeight) {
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
            category: category,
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
  final _ExploreCategory category;
  final bool isFront;
  final double cardHeight;
  final VoidCallback onTap;

  const _StackedCard({
    required this.category,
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
        final bookmarkLeft = cardWidth * category.bookmarkLeftPercent;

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
                      category.title,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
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
                          color: category.accentColor.withValues(alpha: 0.05),
                          child: Center(
                            child: Icon(
                              category.icon,
                              size: 100,
                              color: category.accentColor.withValues(alpha: 0.08),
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
                                  category.volume,
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2,
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  category.subtitle,
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.headlineFont,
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
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Open Archive',
                                          style: TextStyle(
                                            fontFamily: AppTextStyles.bodyFont,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward, size: 16),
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

  const _FilterChip({
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: selected
              ? AppColors.onSecondaryFixedVariant
              : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
