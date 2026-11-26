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
import '../services/storage_service.dart';
import 'app_shell.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: StorageService.isLoggedIn ? '/bookings' : '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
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
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return BookingFormScreen(
            slotIndex: extra?['slotIndex'] as int?,
            bookingId: extra?['bookingId'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/date-picker',
        name: RouteNames.datePicker,
        builder: (context, state) => const DatePickerScreen(),
      ),
      GoRoute(
        path: '/customers/:id',
        name: RouteNames.customerProfile,
        builder: (context, state) => CustomerProfileScreen(
          customerId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/rewards',
        name: RouteNames.rewards,
        builder: (context, state) => const RewardsScreen(),
      ),
      GoRoute(
        path: '/give-reward',
        name: RouteNames.giveReward,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return GiveRewardScreen(
            customerName: extra?['customerName'] as String? ?? 'রাকিব হোসেন',
            rank: extra?['rank'] as int? ?? 1,
            bookings: extra?['bookings'] as int? ?? 24,
          );
        },
      ),
      GoRoute(
        path: '/notifications',
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/team-management',
        name: RouteNames.teamManagement,
        builder: (context, state) => const TeamManagementScreen(),
      ),
      GoRoute(
        path: '/create-account',
        name: RouteNames.createAccount,
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: '/slot-price-settings',
        name: RouteNames.slotPriceSettings,
        builder: (context, state) => const SlotPriceSettingsScreen(),
      ),
    ],
  );
});
