import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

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
      familyName: family?.name ?? 'Unknown Family',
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
}

class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyState = ref.watch(familyStateProvider);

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
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                      ),
                    ),
                    const Text(
                      'Family Archive',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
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
                      const Row(
                        children: [
                          Icon(Icons.home, color: AppColors.primary, size: 28),
                          SizedBox(width: 12),
                          Text(
                            'The Vance Manor',
                            style: TextStyle(
                              fontFamily: AppTextStyles.headlineFont,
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
                                const Text(
                                  'Invite Code',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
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
                                      const SnackBar(
                                        content: Text('Invite code copied!'),
                                        behavior: SnackBarBehavior.floating,
                                        duration: Duration(seconds: 1),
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
                                          style: const TextStyle(
                                            fontFamily: AppTextStyles.bodyFont,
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
                        '${familyState.memberCount} Active Members',
                        style: const TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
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
                    const Text(
                      'Members',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddMemberDialog(context, ref),
                      icon: const Icon(Icons.person_add, size: 18),
                      label: const Text('Add'),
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
                      isCurrentUser: member.userId == 'user_eleanor',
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

  void _showAddMemberDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final roleController = TextEditingController(text: 'Member');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Family Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Enter member name',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: 'Member',
              decoration: const InputDecoration(labelText: 'Role'),
              items: const [
                DropdownMenuItem(value: 'Member', child: Text('Member')),
                DropdownMenuItem(
                  value: 'Co-Curator',
                  child: Text('Co-Curator'),
                ),
                DropdownMenuItem(value: 'Viewer', child: Text('Viewer')),
              ],
              onChanged: (v) => roleController.text = v ?? 'Member',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref
                    .read(familyStateProvider.notifier)
                    .addMember(nameController.text, roleController.text);
                context.pop();
              }
            },
            child: const Text('Add'),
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
    if (member.userId == 'user_eleanor') return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Member'),
        content: Text('Remove ${member.name} from the family?'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(familyStateProvider.notifier)
                  .removeMember(member.userId);
              context.pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.tertiary),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final FamilyMember member;
  final bool isCurrentUser;
  final VoidCallback onRemove;

  const _MemberCard({
    required this.member,
    required this.isCurrentUser,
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
                style: const TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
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
                      style: const TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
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
                        child: const Text(
                          'YOU',
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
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
                  member.role,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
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
