import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final allItems = ref.watch(allItemsProvider);
    final currentUserName = ref.watch(currentUserNameProvider);
    final currentFamily = ref.watch(currentFamilyProvider);
    final familyMembers = ref.watch(familyMembersProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const DrawerMenuButton(),
                        const SizedBox(width: 8),
                        Text(
                          s.appTitle,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback: const ['NotoSansSC'],
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.italic,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.profile),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHighest,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 20,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              width: 3,
                            ),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 60,
                            color: AppColors.primary,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 400,
                              );
                              if (picked != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(s.commonUpdatedAvatar),
                                    backgroundColor: AppColors.secondary,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.profileHeadOfHouse,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: ['NotoSansSC'],
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentUserName,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: const ['NotoSansSC'],
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.profileArchivistSince,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: const ['NotoSansSC'],
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Text(
                  s.profileFamilyArchive,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: const ['NotoSansSC'],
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
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.home,
                              size: 22,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentFamily?.name ?? s.familyTitle,
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.headlineFont,
                                    fontFamilyFallback: const ['NotoSansSC'],
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.profileActiveMembers(familyMembers.length),
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontFamilyFallback: ['NotoSansSC'],
                                    fontSize: 12,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => context.go('/family'),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              s.profileInviteMember,
                              style: const TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback: ['NotoSansSC'],
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                                color: AppColors.onSecondary,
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
                child: Text(
                  s.profileContribution,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: const ['NotoSansSC'],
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
                child: Row(
                  children: [
                    Expanded(
                      child: _ContributionCard(
                        label: s.profileItemsRegistered,
                        value: allItems.value?.length.toString() ?? '0',
                        icon: Icons.inventory_2,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ContributionCard(
                        label: s.profileSpending,
                        value: '----',
                        icon: Icons.payments,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ContributionCard(
                        label: s.profileWasteSaved,
                        value: '----',
                        icon: Icons.eco,
                        color: AppColors.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Text(
                  s.profileTools,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: const ['NotoSansSC'],
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _ProfileToolItem(
                    icon: Icons.upload_file,
                    title: s.profileExportData,
                    subtitle: s.profileExportFormat,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.detailComingSoonMsg),
                          backgroundColor: AppColors.secondary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _ProfileToolItem(
                    icon: Icons.cloud_sync,
                    title: s.profileCloudBackup,
                    subtitle: s.profileBackupHistory,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.detailComingSoonMsg),
                          backgroundColor: AppColors.secondary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _ProfileToolItem(
                    icon: Icons.palette_outlined,
                    title: s.profileTheme,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        s.profileThemeLight,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: ['NotoSansSC'],
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (ctx) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  s.profileTheme,
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.headlineFont,
                                    fontFamilyFallback: ['NotoSansSC'],
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              ListTile(
                                leading: const Icon(Icons.light_mode),
                                title: Text(s.profileThemeLight),
                                onTap: () => Navigator.pop(ctx),
                              ),
                              ListTile(
                                leading: const Icon(Icons.dark_mode),
                                title: Text(s.profileTheme),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _ProfileToolItem(
                    icon: Icons.notifications_outlined,
                    title: s.profileNotifications,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.detailComingSoonMsg),
                          backgroundColor: AppColors.secondary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _ProfileToolItem(
                    icon: Icons.language,
                    title: s.profileLanguage,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        ref.watch(l10nProvider) == AppLang.zh
                            ? s.profileLanguageZh
                            : s.profileLanguageEn,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: ['NotoSansSC'],
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (ctx) {
                          final currentLang = ref.read(l10nProvider);
                          return SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    s.profileSelectLanguage,
                                    style: const TextStyle(
                                      fontFamily: AppTextStyles.headlineFont,
                                      fontFamilyFallback: ['NotoSansSC'],
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                ListTile(
                                  leading: currentLang == AppLang.zh
                                      ? const Icon(
                                          Icons.check,
                                          color: AppColors.primary,
                                        )
                                      : const SizedBox(width: 24),
                                  title: Text(
                                    s.profileLanguageZh,
                                    style: const TextStyle(
                                      fontFamilyFallback: ['NotoSansSC'],
                                    ),
                                  ),
                                  onTap: () {
                                    ref
                                        .read(l10nProvider.notifier)
                                        .setLang(AppLang.zh);
                                    Navigator.pop(ctx);
                                  },
                                ),
                                ListTile(
                                  leading: currentLang == AppLang.en
                                      ? const Icon(
                                          Icons.check,
                                          color: AppColors.primary,
                                        )
                                      : const SizedBox(width: 24),
                                  title: Text(s.profileLanguageEn),
                                  onTap: () {
                                    ref
                                        .read(l10nProvider.notifier)
                                        .setLang(AppLang.en);
                                    Navigator.pop(ctx);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _ProfileToolItem(
                    icon: Icons.tune,
                    title: s.profileStoragePresets,
                    subtitle: s.profileStoragePresetsHint,
                    onTap: () => context.go(AppRoutes.storagePresets),
                  ),
                  const SizedBox(height: 8),
                  _ProfileToolItem(
                    icon: Icons.bar_chart,
                    title: s.profileStatistics,
                    onTap: () => context.go(AppRoutes.statistics),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: Text(
                            s.profileSignOut,
                            style: const TextStyle(
                              fontFamilyFallback: ['NotoSansSC'],
                            ),
                          ),
                          content: Text(
                            s.profileSignOutConfirm,
                            style: const TextStyle(
                              fontFamilyFallback: ['NotoSansSC'],
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                s.profileCancel,
                                style: const TextStyle(
                                  fontFamilyFallback: ['NotoSansSC'],
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.of(ctx).pop();
                                await ref
                                    .read(authStateProvider.notifier)
                                    .logout();
                                if (context.mounted) {
                                  context.go('/login');
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.tertiary,
                              ),
                              child: Text(
                                s.profileSignOutAction,
                                style: const TextStyle(
                                  fontFamilyFallback: ['NotoSansSC'],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.tertiary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout, color: AppColors.tertiary),
                          const SizedBox(width: 8),
                          Text(
                            s.profileSignOut,
                            style: const TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback: ['NotoSansSC'],
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.tertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContributionCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ContributionCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: ['NotoSansSC'],
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: const ['NotoSansSC'],
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileToolItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _ProfileToolItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: ['NotoSansSC'],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: ['NotoSansSC'],
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
          ],
        ),
      ),
    );
  }
}

class StoragePresetsScreen extends ConsumerStatefulWidget {
  const StoragePresetsScreen({super.key});

  @override
  ConsumerState<StoragePresetsScreen> createState() =>
      _StoragePresetsScreenState();
}

class _StoragePresetsScreenState extends ConsumerState<StoragePresetsScreen> {
  late final _repository = ref.read(importPreferencesRepositoryProvider);
  late ImportPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = _repository.getPreferences();
  }

  void _reloadPrefs() {
    setState(() {
      _prefs = _repository.getPreferences();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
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
        title: Text(
          s.profileStoragePresetsTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.headlineFont,
            fontFamilyFallback: ['NotoSansSC'],
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              s.profileStoragePresetsDescription,
              style: const TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: ['NotoSansSC'],
                fontSize: 13,
                color: AppColors.onSurface,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _PresetSectionHeader(
            title: s.profileStoragePresetsByItem,
            actionLabel: s.profileStoragePresetsAddItem,
            onTap: () => _showItemPresetEditor(context, initialLocation: null),
          ),
          const SizedBox(height: 12),
          if (_prefs.itemLocationPresets.isEmpty)
            _PresetEmptyState(label: s.profileStoragePresetsEmptyItem)
          else
            ..._prefs.itemLocationPresets.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PresetTile(
                  title: entry.key,
                  subtitle: s.location(entry.value),
                  onTap: () => _showItemPresetEditor(
                    context,
                    initialName: entry.key,
                    initialLocation: entry.value,
                  ),
                  onDelete: () => _confirmDeleteItemPreset(
                    context,
                    itemName: entry.key,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          _PresetSectionHeader(
            title: s.profileStoragePresetsByCategory,
            actionLabel: s.profileStoragePresetsAddCategory,
            onTap: () => _showCategoryPresetEditor(context),
          ),
          const SizedBox(height: 12),
          if (_prefs.categoryLocationPresets.isEmpty)
            _PresetEmptyState(label: s.profileStoragePresetsEmptyCategory)
          else
            ..._prefs.categoryLocationPresets.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PresetTile(
                  title: s.category(entry.key),
                  subtitle: s.location(entry.value),
                  onTap: () => _showCategoryPresetEditor(
                    context,
                    initialCategory: entry.key,
                    initialLocation: entry.value,
                  ),
                  onDelete: () => _confirmDeleteCategoryPreset(
                    context,
                    categoryKey: entry.key,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showItemPresetEditor(
    BuildContext context, {
    String? initialName,
    String? initialLocation,
  }) async {
    final s = S(ref.read(l10nProvider));
    final nameController = TextEditingController(text: initialName ?? '');
    String selectedLocation =
        AppConstants.defaultLocations.contains(initialLocation)
            ? initialLocation!
            : AppConstants.defaultLocations.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.profileStoragePresetsAddItem,
                style: const TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontFamilyFallback: ['NotoSansSC'],
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: s.profileStoragePresetsItemName,
                  hintText: s.profileStoragePresetsItemNameHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedLocation,
                decoration: InputDecoration(
                  labelText: s.profileStoragePresetsChooseLocation,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: AppConstants.defaultLocations
                    .map(
                      (location) => DropdownMenuItem(
                        value: location,
                        child: Text(s.location(location)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setSheetState(() => selectedLocation = value);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    await _repository.saveItemLocationPreset(name, selectedLocation);
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    _reloadPrefs();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(s.profileStoragePresetsSaved),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Text(s.commonSave),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCategoryPresetEditor(
    BuildContext context, {
    String? initialCategory,
    String? initialLocation,
  }) async {
    final s = S(ref.read(l10nProvider));
    String selectedCategory = CategoryGroup.allKeys.contains(initialCategory)
        ? initialCategory!
        : CategoryGroup.allKeys.first;
    String selectedLocation =
        AppConstants.defaultLocations.contains(initialLocation)
            ? initialLocation!
            : AppConstants.defaultLocations.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.profileStoragePresetsAddCategory,
                style: const TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontFamilyFallback: ['NotoSansSC'],
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: InputDecoration(
                  labelText: s.profileStoragePresetsChooseCategory,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: CategoryGroup.allKeys
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(s.category(category)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setSheetState(() => selectedCategory = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedLocation,
                decoration: InputDecoration(
                  labelText: s.profileStoragePresetsChooseLocation,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: AppConstants.defaultLocations
                    .map(
                      (location) => DropdownMenuItem(
                        value: location,
                        child: Text(s.location(location)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setSheetState(() => selectedLocation = value);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await _repository.saveCategoryLocationPreset(
                      selectedCategory,
                      selectedLocation,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    _reloadPrefs();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(s.profileStoragePresetsSaved),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Text(s.commonSave),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteItemPreset(
    BuildContext context, {
    required String itemName,
  }) async {
    final s = S(ref.read(l10nProvider));

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.profileStoragePresetsDeleteTitle),
        content: Text(s.profileStoragePresetsDeleteItemConfirm(itemName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.profileCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.shoppingDelete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await _repository.removeItemLocationPreset(itemName);
    _reloadPrefs();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.profileStoragePresetsDeleted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmDeleteCategoryPreset(
    BuildContext context, {
    required String categoryKey,
  }) async {
    final s = S(ref.read(l10nProvider));

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.profileStoragePresetsDeleteTitle),
        content: Text(
          s.profileStoragePresetsDeleteCategoryConfirm(s.category(categoryKey)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.profileCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.shoppingDelete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await _repository.removeCategoryLocationPreset(categoryKey);
    _reloadPrefs();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.profileStoragePresetsDeleted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _PresetSectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onTap;

  const _PresetSectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: ['NotoSansSC'],
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        TextButton(onPressed: onTap, child: Text(actionLabel)),
      ],
    );
  }
}

class _PresetEmptyState extends StatelessWidget {
  final String label;

  const _PresetEmptyState({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: AppTextStyles.bodyFont,
          fontFamilyFallback: ['NotoSansSC'],
          fontSize: 13,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PresetTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: ['NotoSansSC'],
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: ['NotoSansSC'],
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
