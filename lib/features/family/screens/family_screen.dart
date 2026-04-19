import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/user.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';

final familyStateProvider = StateNotifierProvider<FamilyNotifier, FamilyState>((
  ref,
) {
  final repo = ref.watch(familyRepositoryProvider);
  return FamilyNotifier(repo);
});

class FamilyState {
  final String familyName;
  final String inviteCode;
  final List<FamilyMember> members;
  final int memberCount;

  const FamilyState({
    required this.familyName,
    required this.inviteCode,
    required this.members,
    required this.memberCount,
  });

  factory FamilyState.initial(FamilyRepository repo) {
    final family = repo.getFamily();
    final membersData = repo.getMembers();
    return FamilyState(
      familyName: family?.name ?? S(AppLang.zh).commonUnknownFamily,
      inviteCode: repo.getInviteCode(),
      members: membersData
          .map(
            (m) => FamilyMember(
              userId: m['user_id'] as String,
              name: m['name'] as String,
              role: m['role'] as String,
            ),
          )
          .toList(),
      memberCount: membersData.length,
    );
  }
}

class FamilyMember {
  final String userId;
  final String name;
  final String role;

  const FamilyMember({
    required this.userId,
    required this.name,
    required this.role,
  });
}

class FamilyNotifier extends StateNotifier<FamilyState> {
  final FamilyRepository _repository;

  FamilyNotifier(this._repository) : super(FamilyState.initial(_repository));

  Future<void> addMember(String name, String role) async {
    await _repository.addMember(name, role);
    state = FamilyState.initial(_repository);
  }

  Future<void> removeMember(String userId) async {
    await _repository.removeMember(userId);
    state = FamilyState.initial(_repository);
  }

  Future<void> updateFamilyName(String name) async {
    await _repository.updateFamilyName(name);
    state = FamilyState.initial(_repository);
  }

  Future<bool> joinFamily(String inviteCode, {required User user}) async {
    final didJoin = await _repository.joinFamily(inviteCode, user);
    if (didJoin) {
      state = FamilyState.initial(_repository);
    }
    return didJoin;
  }
}

class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final familyState = ref.watch(familyStateProvider);
    final currentFamily = ref.watch(currentFamilyProvider);
    final currentUserId = ref.watch(currentUserIdProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    Text(
                      s.familyTitle,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.home,
                            color: AppColors.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            currentFamily?.name ?? familyState.familyName,
                            style: TextStyle(
                              fontFamily: AppTextStyles.headlineFont,
                              fontFamilyFallback:
                                  AppTextStyles.headlineFontFallback,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.familyYourCode,
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontFamilyFallback:
                                        AppTextStyles.bodyFontFallback,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(
                                        text: familyState.inviteCode,
                                      ),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(s.familyCopied),
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondaryFixed,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          familyState.inviteCode,
                                          style: TextStyle(
                                            fontFamily: AppTextStyles.bodyFont,
                                            fontFamilyFallback:
                                                AppTextStyles.bodyFontFallback,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 4,
                                            color: AppColors
                                                .onSecondaryFixedVariant,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.copy,
                                          size: 16,
                                          color:
                                              AppColors.onSecondaryFixedVariant,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${familyState.memberCount} ${s.familyMembers}',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.familyMembers,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: currentUser == null
                          ? null
                          : () => _showJoinFamilyDialog(
                                context,
                                ref,
                                currentUser,
                              ),
                      icon: const Icon(Icons.input, size: 18),
                      label: Text(s.familyJoin),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddMemberDialog(context, ref),
                      icon: const Icon(Icons.person_add, size: 18),
                      label: Text(s.familyAdd),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final member = familyState.members[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _MemberCard(
                      member: member,
                      isCurrentUser: member.userId == currentUserId,
                      youLabel: s.familyYou,
                      roleLabel: s.role(member.role),
                      onRemove: () => _confirmRemove(context, ref, member),
                    ),
                  );
                }, childCount: familyState.members.length),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinFamilyDialog(
    BuildContext context,
    WidgetRef ref,
    User currentUser,
  ) {
    final s = S(ref.read(l10nProvider));
    final inviteCodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s.familyJoin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.familyJoinHint,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: inviteCodeController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: s.familyJoinWithCode,
                hintText: s.familyJoinWithCode,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.familyCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final didJoin = await ref
                  .read(familyStateProvider.notifier)
                  .joinFamily(
                    inviteCodeController.text,
                    user: currentUser,
                  );
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ref.read(authStateProvider.notifier).checkAuth();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    didJoin ? s.familyJoinSuccess : s.familyJoinFailed,
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Text(s.familyJoin),
          ),
        ],
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context, WidgetRef ref) {
    final s = S(ref.read(l10nProvider));
    final nameController = TextEditingController();
    String selectedRole = 'member';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s.familyAddMember),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: s.familyMemberName,
                hintText: s.familyMemberName,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: 'member',
              decoration: InputDecoration(labelText: s.familyRole),
              items: [
                DropdownMenuItem(
                  value: 'member',
                  child: Text(s.familyRoleMember),
                ),
                DropdownMenuItem(
                  value: 'co_curator',
                  child: Text(s.familyRoleCoCurating),
                ),
                DropdownMenuItem(
                  value: 'viewer',
                  child: Text(s.familyRoleViewer),
                ),
              ],
              onChanged: (v) => selectedRole = v ?? 'member',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.familyCancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref
                    .read(familyStateProvider.notifier)
                    .addMember(nameController.text, selectedRole);
                Navigator.of(context).pop();
              }
            },
            child: Text(s.familyAdd),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    FamilyMember member,
  ) {
    final s = S(ref.read(l10nProvider));
    final currentUserId = ref.read(currentUserIdProvider);
    if (member.userId == currentUserId) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s.familyRemoveTitle),
        content: Text(s.familyRemoveConfirm(member.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.familyCancel),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(familyStateProvider.notifier)
                  .removeMember(member.userId);
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.tertiary),
            child: Text(s.familyRemove),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final FamilyMember member;
  final bool isCurrentUser;
  final String youLabel;
  final String roleLabel;
  final VoidCallback onRemove;

  const _MemberCard({
    required this.member,
    required this.isCurrentUser,
    required this.youLabel,
    required this.roleLabel,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.tertiary,
      AppColors.primaryContainer,
    ];
    final colorIndex = member.userId.hashCode.abs() % colors.length;
    final avatarColor = colors[colorIndex];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: avatarColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                member.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontFamilyFallback: AppTextStyles.headlineFontFallback,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      member.name,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    if (isCurrentUser) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          youLabel,
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  roleLabel,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!isCurrentUser)
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                Icons.person_remove,
                color: AppColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
