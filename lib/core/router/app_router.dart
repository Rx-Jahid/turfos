import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/booking/presentation/screens/booking_list_screen.dart';
import '../../features/booking/presentation/screens/booking_form_screen.dart';
import '../../features/booking/presentation/screens/date_picker_screen.dart';
import '../../features/accounts/presentation/screens/accounts_screen.dart';
import '../../features/customers/presentation/screens/customer_list_screen.dart';
import '../../features/customers/presentation/screens/customer_profile_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/rewards/presentation/screens/rewards_screen.dart';
import '../../features/rewards/presentation/screens/give_reward_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/team_management_screen.dart';
import '../../features/settings/presentation/screens/create_account_screen.dart';
import '../../features/settings/presentation/screens/slot_price_settings_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import 'app_shell.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: StorageService.isLoggedIn ? '/bookings' : '/login',
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isAuthRoute = path == '/login' || path == '/register';

      if (FirebaseService.isConfigured) {
        final loggedIn = StorageService.isLoggedIn;
        if (!loggedIn && !isAuthRoute) {
          return '/login';
        }
        if (loggedIn && isAuthRoute) {
          return '/bookings';
        }
      }

      if (!isAuthRoute) {
        final user = ref.read(currentUserProvider);
        if (path == '/slot-price-settings' && !user.isManagerOrAdmin) {
          return '/settings';
        }
        if ((path == '/team-management' || path == '/create-account') &&
            !user.isManagerOrAdmin) {
          return '/settings';
        }
        if (path == '/give-reward' && !user.hasDiscountPermission) {
          return '/rewards';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        name: RouteNames.register,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const RegisterScreen()),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) {
          return _AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accounts',
                name: RouteNames.accounts,
                builder: (context, state) => const AccountsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                name: RouteNames.reports,
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                name: RouteNames.bookings,
                builder: (context, state) => const BookingListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                name: RouteNames.customers,
                builder: (context, state) => const CustomerListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: RouteNames.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/booking-form',
        name: RouteNames.bookingForm,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return _buildTransitionPage(
            state,
            BookingFormScreen(
              slotIndex: extra?['slotIndex'] as int?,
              bookingId: extra?['bookingId'] as String?,
            ),
          );
        },
      ),
      GoRoute(
        path: '/date-picker',
        name: RouteNames.datePicker,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const DatePickerScreen()),
      ),
      GoRoute(
        path: '/customers/:id',
        name: RouteNames.customerProfile,
        pageBuilder: (context, state) => _buildTransitionPage(
          state,
          CustomerProfileScreen(
            customerId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: '/rewards',
        name: RouteNames.rewards,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const RewardsScreen()),
      ),
      GoRoute(
        path: '/give-reward',
        name: RouteNames.giveReward,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return _buildTransitionPage(
            state,
            GiveRewardScreen(
              customerName: extra?['customerName'] as String? ?? '',
              rank: extra?['rank'] as int? ?? 1,
              bookings: extra?['bookings'] as int? ?? 0,
            ),
          );
        },
      ),
      GoRoute(
        path: '/notifications',
        name: RouteNames.notifications,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: '/team-management',
        name: RouteNames.teamManagement,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const TeamManagementScreen()),
      ),
      GoRoute(
        path: '/create-account',
        name: RouteNames.createAccount,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const CreateAccountScreen()),
      ),
      GoRoute(
        path: '/slot-price-settings',
        name: RouteNames.slotPriceSettings,
        pageBuilder: (context, state) =>
            _buildTransitionPage(state, const SlotPriceSettingsScreen()),
      ),
    ],
  );
});

CustomTransitionPage<void> _buildTransitionPage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _AnimatedBranchContainer extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;

  const _AnimatedBranchContainer({
    required this.currentIndex,
    required this.children,
  });

  @override
  State<_AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<_AnimatedBranchContainer> {
  int _previousIndex = 0;
  double _direction = 1.0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;
  }

  @override
  void didUpdateWidget(covariant _AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _direction = widget.currentIndex > _previousIndex ? 1.0 : -1.0;
      _previousIndex = oldWidget.currentIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(widget.currentIndex),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset((1 - value) * 32 * _direction, 0),
            child: child,
          ),
        );
      },
      child: IndexedStack(
        index: widget.currentIndex,
        children: widget.children,
      ),
    );
  }
}
