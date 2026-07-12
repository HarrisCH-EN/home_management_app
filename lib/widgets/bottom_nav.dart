import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/motion.dart';
import 'package:home_management_app/core/theme/typography.dart';

class AppBottomNav extends ConsumerWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        return;
      case 1:
        context.go(AppRoutes.inventory);
        return;
      case 2:
        context.go(AppRoutes.shopping);
        return;
      case 3:
        context.go(AppRoutes.profile);
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow.withValues(alpha: 0.9),
        borderRadius: AppRadii.extraLargeBorder,
        boxShadow: AppShadows.floating,
      ),
      child: ClipRRect(
        borderRadius: AppRadii.extraLargeBorder,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  tapKey: const Key('bottom_nav_home'),
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: s.navHome,
                  isSelected: currentIndex == 0,
                  onTap: () => _onTap(context, 0),
                ),
                _NavItem(
                  tapKey: const Key('bottom_nav_inventory'),
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2,
                  label: s.navInventory,
                  isSelected: currentIndex == 1,
                  onTap: () => _onTap(context, 1),
                ),
                _NavItem(
                  tapKey: const Key('bottom_nav_shopping'),
                  icon: Icons.shopping_basket_outlined,
                  activeIcon: Icons.shopping_basket,
                  label: s.navShopping,
                  isSelected: currentIndex == 2,
                  onTap: () => _onTap(context, 2),
                ),
                _NavItem(
                  tapKey: const Key('bottom_nav_profile'),
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: s.navProfile,
                  isSelected: currentIndex == 3,
                  onTap: () => _onTap(context, 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Key? tapKey;

  const _NavItem({
    this.tapKey,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = widget.isSelected;
    final foregroundColor = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;
    final backgroundColor = isSelected
        ? colorScheme.primary.withValues(alpha: _pressed ? 0.92 : 1)
        : colorScheme.primary.withValues(alpha: _pressed ? 0.08 : 0);
    final scale = _pressed ? 0.96 : 1.0;
    final iconOffsetY = isSelected ? (_pressed ? -1.0 : -2.0) : 0.0;

    return Flexible(
      child: GestureDetector(
        key: widget.tapKey,
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: scale,
          duration: AppDurations.quick,
          curve: AppCurves.emphasized,
          child: AnimatedContainer(
            duration: AppDurations.standard,
            curve: AppCurves.standard,
            padding: EdgeInsets.symmetric(
              horizontal: isSelected ? 12 : 8,
              vertical: isSelected ? 8 : 6,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: AppRadii.largeBorder,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSlide(
                  duration: AppDurations.standard,
                  curve: AppCurves.emphasized,
                  offset: Offset(0, iconOffsetY / 22),
                  child: AnimatedScale(
                    scale: isSelected ? 1.08 : 1,
                    duration: AppDurations.standard,
                    curve: AppCurves.emphasized,
                    child: Icon(
                      isSelected ? widget.activeIcon : widget.icon,
                      size: 22,
                      color: foregroundColor,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: AppDurations.standard,
                  curve: AppCurves.standard,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: isSelected ? 10.5 : 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: isSelected ? 0.35 : 0.5,
                    color: foregroundColor,
                  ),
                  child: AnimatedOpacity(
                    duration: AppDurations.quick,
                    curve: AppCurves.standard,
                    opacity: isSelected ? 1 : 0.82,
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
