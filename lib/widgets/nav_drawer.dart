import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';

class NavDrawer extends StatelessWidget {
  const NavDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 32,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'The Curator',
                    style: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Eleanor Vance',
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.history_edu,
                        size: 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Archive Est. 2024',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _DrawerMenuItem(
              icon: Icons.person_outline,
              label: 'Profile',
              isSelected: true,
              onTap: () {
                Navigator.of(context).pop();
                context.go(AppRoutes.profile);
              },
            ),
            _DrawerMenuItem(
              icon: Icons.group,
              label: 'Family Archive',
              onTap: () {
                Navigator.of(context).pop();
                context.go(AppRoutes.profile);
              },
            ),
            _DrawerMenuItem(
              icon: Icons.upload_file,
              label: 'Export Data',
              onTap: () {
                Navigator.of(context).pop();
                _showUnderDevelopment(context);
              },
            ),
            _DrawerMenuItem(
              icon: Icons.cloud_sync,
              label: 'Backup History',
              onTap: () {
                Navigator.of(context).pop();
                _showUnderDevelopment(context);
              },
            ),
            _DrawerMenuItem(
              icon: Icons.tune,
              label: 'App Preferences',
              onTap: () {
                Navigator.of(context).pop();
                _showUnderDevelopment(context);
              },
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'V',
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Vance Household Ledger',
                    style: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnderDevelopment(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '开发中',
          style: TextStyle(
            fontFamily: AppTextStyles.headlineFont,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          '此功能正在开发中，敬请期待。',
          style: TextStyle(fontFamily: AppTextStyles.bodyFont),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('好的'),
          ),
        ],
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceVariant : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.primary : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
