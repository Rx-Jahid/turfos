import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/router/route_names.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class TeamManagementScreen extends ConsumerWidget {
  const TeamManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamMembersProvider);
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
          : ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          ...team.map((m) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                child: ListTile(
                  leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: Text(m.name.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('আইডি: ${m.userId} · ${m.phone}'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: m.role == UserRole.manager ? const Color(0xFFE8F0FE) : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: Text(
                    m.role.labelBn,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: m.role == UserRole.manager ? const Color(0xFF1967D2) : AppColors.paidFg,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => context.pushNamed(RouteNames.createAccount),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
