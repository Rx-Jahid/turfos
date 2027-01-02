import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class TeamManagementScreen extends ConsumerWidget {
  const TeamManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamMembersProvider);
    final currentUser = ref.watch(currentUserProvider);
    final isLoading = ref.watch(teamLoadingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.teamAndAccounts),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: isLoading && team.isEmpty
          ? const LoadingWidget()
          : team.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'কোনো টিম মেম্বার পাওয়া যায়নি',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.pushNamed(RouteNames.createAccount),
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: const Text('নতুন মেম্বার যোগ করুন'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                      AppSizes.lg, AppSizes.lg, AppSizes.lg, 96),
                  itemCount: team.length,
                  itemBuilder: (context, index) {
                    final m = team[index];
                    final isSelf = m.id == currentUser.id ||
                        (m.userId.isNotEmpty &&
                            m.userId.toLowerCase() ==
                                currentUser.userId.toLowerCase());
                    final initial = m.name.trim().isNotEmpty
                        ? m.name.trim().substring(0, 1)
                        : 'U';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        border: Border.all(
                          color: m.isBlocked
                              ? const Color(0xFFFCA5A5)
                              : AppColors.border,
                        ),
                      ),
                      child: Material(
                        color: m.isBlocked
                            ? const Color(0xFFFEF2F2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        child: ListTile(
                          onTap: () => _showMemberActionsSheet(
                              context, ref, m, isSelf),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: m.isBlocked
                                ? const Color(0xFFFEE2E2)
                                : const Color(0xFFE8F5E9),
                            child: Text(
                              initial,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: m.isBlocked
                                    ? const Color(0xFFC62828)
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  isSelf ? '${m.name} (আপনি)' : m.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: m.role == UserRole.admin
                                      ? const Color(0xFFFEF3C7)
                                      : (m.role == UserRole.manager
                                          ? const Color(0xFFE8F0FE)
                                          : const Color(0xFFE8F5E9)),
                                  borderRadius: BorderRadius.circular(
                                      AppSizes.radiusFull),
                                ),
                                child: Text(
                                  m.role.labelBn,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: m.role == UserRole.admin
                                        ? const Color(0xFFB45309)
                                        : (m.role == UserRole.manager
                                            ? const Color(0xFF1967D2)
                                            : AppColors.paidFg),
                                  ),
                                ),
                              ),
                              if (m.isBlocked) ...[
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(
                                        AppSizes.radiusFull),
                                  ),
                                  child: const Text(
                                    'ব্লকড',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFC62828),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              Text(
                                'আইডি: ${m.userId}${m.phone.isNotEmpty ? ' · ${m.phone}' : ''}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.more_vert_rounded,
                                color: AppColors.textSecondary),
                            onPressed: () => _showMemberActionsSheet(
                                context, ref, m, isSelf),
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => context.pushNamed(RouteNames.createAccount),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('নতুন মেম্বার',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  static void _showMemberActionsSheet(
    BuildContext context,
    WidgetRef ref,
    UserModel member,
    bool isSelf,
  ) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                Text(
                  '${member.name} (${member.role.labelBn})',
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink),
                ),
                Text(
                  'আইডি: ${member.userId}',
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.md),
                ListTile(
                  leading: const Icon(Icons.edit_outlined,
                      color: AppColors.primary),
                  title: const Text('তথ্য, রোল ও পারমিশন এডিট করুন',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _showEditMemberSheet(context, ref, member);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.lock_reset_rounded,
                      color: AppColors.primaryBlue),
                  title: Text(
                    isSelf
                        ? 'নিজের পাসওয়ার্ড পরিবর্তন করুন'
                        : 'নতুন পাসওয়ার্ড সেট / পরিবর্তন করুন',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    showChangePasswordDialog(
                      context,
                      ref,
                      member: member,
                      isSelf: isSelf,
                    );
                  },
                ),
                if (!isSelf) ...[
                  ListTile(
                    leading: Icon(
                      member.isBlocked
                          ? Icons.check_circle_outline_rounded
                          : Icons.block_rounded,
                      color: member.isBlocked
                          ? AppColors.paidFg
                          : const Color(0xFFB45309),
                    ),
                    title: Text(
                      member.isBlocked
                          ? 'ইউজারকে আনব্লক করুন'
                          : 'ইউজারকে ব্লক করুন',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: member.isBlocked
                            ? AppColors.paidFg
                            : const Color(0xFFB45309),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _confirmBlockToggle(context, ref, member);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded,
                        color: Color(0xFFC62828)),
                    title: const Text(
                      'ইউজার ডিলিট করুন',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC62828)),
                    ),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _confirmDelete(context, ref, member);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _showEditMemberSheet(
    BuildContext context,
    WidgetRef ref,
    UserModel member,
  ) async {
    final online = await ConnectivityService.ensureOnline(context);
    if (!online || !context.mounted) return;

    final nameCtrl = TextEditingController(text: member.name);
    final phoneCtrl = TextEditingController(text: member.phone);
    UserRole role = member.role;
    bool canBooking = member.canAddEditBooking;
    bool canReports = member.canViewReports;
    bool canDiscount = member.canGiveDiscount;
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSizes.xl,
                AppSizes.lg,
                AppSizes.xl,
                MediaQuery.of(ctx).viewInsets.bottom + AppSizes.xl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'মেম্বার তথ্য ও পারমিশন এডিট',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSizes.md),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'নাম'),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'মোবাইল নম্বর'),
                    ),
                    const SizedBox(height: AppSizes.md),
                    const Text('রোল',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: UserRole.values.map((r) {
                        final selected = role == r;
                        return ChoiceChip(
                          label: Text(r.labelBn),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : AppColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setSheetState(() => role = r),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: canBooking,
                      activeColor: AppColors.primary,
                      title: const Text('বুকিং যোগ/এডিট করতে পারবে'),
                      onChanged: (v) => setSheetState(() => canBooking = v),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: canReports,
                      activeColor: AppColors.primary,
                      title: const Text('রিপোর্ট দেখতে পারবে'),
                      onChanged: (v) => setSheetState(() => canReports = v),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: canDiscount,
                      activeColor: AppColors.primary,
                      title: const Text('ছাড় (Discount) দিতে পারবে'),
                      onChanged: (v) => setSheetState(() => canDiscount = v),
                    ),
                    const SizedBox(height: AppSizes.md),
                    ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final ok =
                                  await ConnectivityService.ensureOnline(ctx);
                              if (!ok) return;
                              setSheetState(() => isSaving = true);
                              final updated = member.copyWith(
                                name: nameCtrl.text.trim().isEmpty
                                    ? member.name
                                    : nameCtrl.text.trim(),
                                phone: phoneCtrl.text.trim(),
                                role: role,
                                canAddEditBooking: canBooking,
                                canViewReports: canReports,
                                canGiveDiscount: canDiscount,
                              );
                              await ref
                                  .read(teamMembersProvider.notifier)
                                  .updateMember(updated);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'মেম্বারের তথ্য আপডেট হয়েছে')),
                                );
                              }
                            },
                      child: Text(isSaving ? 'সেভ হচ্ছে...' : 'আপডেট করুন'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Future<void> showChangePasswordDialog(
    BuildContext context,
    WidgetRef ref, {
    required UserModel member,
    required bool isSelf,
  }) async {
    final online = await ConnectivityService.ensureOnline(context);
    if (!online || !context.mounted) return;

    final currentPwdCtrl = TextEditingController();
    final newPwdCtrl = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool isSaving = false;
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(isSelf
                  ? 'নিজের পাসওয়ার্ড পরিবর্তন'
                  : '${member.name}-এর পাসওয়ার্ড পরিবর্তন'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isSelf)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        'নতুন পাসওয়ার্ড সেট করতে ওই অ্যাকাউন্টের বর্তমান পাসওয়ার্ড দিন।',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  TextField(
                    controller: currentPwdCtrl,
                    obscureText: obscureCurrent,
                    decoration: InputDecoration(
                      labelText: 'বর্তমান পাসওয়ার্ড',
                      suffixIcon: IconButton(
                        icon: Icon(obscureCurrent
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setDialogState(
                            () => obscureCurrent = !obscureCurrent),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newPwdCtrl,
                    obscureText: obscureNew,
                    decoration: InputDecoration(
                      labelText: 'নতুন পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)',
                      suffixIcon: IconButton(
                        icon: Icon(obscureNew
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () =>
                            setDialogState(() => obscureNew = !obscureNew),
                      ),
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFFC62828)),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(ctx),
                  child: const Text('বাতিল'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final cur = currentPwdCtrl.text;
                          final next = newPwdCtrl.text;
                          if (cur.isEmpty || next.length < 6) {
                            setDialogState(() => errorMsg =
                                'বর্তমান পাসওয়ার্ড ও কমপক্ষে ৬ অক্ষরের নতুন পাসওয়ার্ড দিন');
                            return;
                          }
                          final ok =
                              await ConnectivityService.ensureOnline(ctx);
                          if (!ok) return;
                          setDialogState(() {
                            isSaving = true;
                            errorMsg = null;
                          });
                          try {
                            final repo = ref.read(authRepositoryProvider);
                            if (isSelf) {
                              await repo.changeOwnPassword(
                                currentPassword: cur,
                                newPassword: next,
                              );
                            } else {
                              await repo.changeMemberPassword(
                                userId: member.userId,
                                currentPassword: cur,
                                newPassword: next,
                              );
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে!'),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                              errorMsg = 'বর্তমান পাসওয়ার্ড ভুল বা নেটওয়ার্ক সমস্যা';
                            });
                          }
                        },
                  child: Text(isSaving ? 'সেভ হচ্ছে...' : 'পরিবর্তন করুন'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Future<void> _confirmBlockToggle(
    BuildContext context,
    WidgetRef ref,
    UserModel member,
  ) async {
    final online = await ConnectivityService.ensureOnline(context);
    if (!online || !context.mounted) return;

    final willBlock = !member.isBlocked;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(willBlock ? 'ইউজার ব্লক করবেন?' : 'ইউজার আনব্লক করবেন?'),
        content: Text(
          willBlock
              ? '${member.name}-কে ব্লক করলে সে আর অ্যাপে লগইন বা কোনো কাজ করতে পারবে না।'
              : '${member.name}-কে আনব্লক করলে সে আবার অ্যাপ ব্যবহার করতে পারবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  willBlock ? const Color(0xFFB45309) : AppColors.primary,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(willBlock ? 'ব্লক করুন' : 'আনব্লক করুন'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await ref
        .read(teamMembersProvider.notifier)
        .setMemberBlocked(member.id, willBlock);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(willBlock
              ? '${member.name}-কে ব্লক করা হয়েছে'
              : '${member.name}-কে আনব্লক করা হয়েছে'),
        ),
      );
    }
  }

  static Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    UserModel member,
  ) async {
    final online = await ConnectivityService.ensureOnline(context);
    if (!online || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ইউজার ডিলিট করবেন?'),
        content: Text(
          '${member.name} (${member.userId})-কে ডিলিট করলে সে আর অ্যাপে প্রবেশ করতে পারবে না।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ডিলিট করুন'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(teamMembersProvider.notifier).deleteMember(member.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${member.name}-কে ডিলিট করা হয়েছে')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ডিলিট ব্যর্থ হয়েছে: $e')),
        );
      }
    }
  }
}
