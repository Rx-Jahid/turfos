import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../../shared/widgets/offline_banner.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onItemTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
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
        bottomNavigationBar: CurvedNavigationBar(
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
      ),
    );
  }
}
