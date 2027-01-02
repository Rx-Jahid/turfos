import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../shared/widgets/offline_banner.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onItemTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<UserModel>(currentUserProvider, (prev, next) async {
      if (next.isBlocked && (prev == null || !prev.isBlocked)) {
        await ref.read(authRepositoryProvider).logout();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('আপনার অ্যাকাউন্টটি অ্যাডমিন দ্বারা ব্লক করা হয়েছে।'),
              backgroundColor: Color(0xFFC62828),
            ),
          );
          context.go('/login');
        }
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.primaryDark,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        body: Column(
          children: [
            const OfflineBanner(),
            Expanded(child: navigationShell),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CurvedNavigationBar(
              index: navigationShell.currentIndex,
              height: 60.0,
              items: const <Widget>[
                Tooltip(
                  message: AppStrings.accounts,
                  child: Icon(Icons.account_balance_wallet_rounded, size: 25, color: Colors.white),
                ),
                Tooltip(
                  message: AppStrings.reports,
                  child: Icon(Icons.analytics_rounded, size: 25, color: Colors.white),
                ),
                Tooltip(
                  message: AppStrings.bookings,
                  child: Icon(Icons.calendar_month_rounded, size: 27, color: Colors.white),
                ),
                Tooltip(
                  message: AppStrings.customers,
                  child: Icon(Icons.people_rounded, size: 25, color: Colors.white),
                ),
                Tooltip(
                  message: AppStrings.settings,
                  child: Icon(Icons.settings_rounded, size: 25, color: Colors.white),
                ),
              ],
              color: AppColors.primaryDark,
              buttonBackgroundColor: AppColors.primaryLight,
              backgroundColor: Colors.transparent,
              animationCurve: Curves.easeOutCubic,
              animationDuration: const Duration(milliseconds: 280),
              onTap: _onItemTapped,
            ),
            Container(
              color: AppColors.primaryDark,
              height: MediaQuery.viewPaddingOf(context).bottom,
            ),
          ],
        ),
      ),
    );
  }
}
