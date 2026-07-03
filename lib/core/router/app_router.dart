import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/billing/presentation/billing_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/purchase/presentation/purchase_screen.dart';
import '../../features/sales/presentation/sales_screen.dart';
import '../../features/accounting/presentation/accounting_screen.dart';
import '../../features/gst/presentation/gst_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/users_roles/presentation/users_roles_screen.dart';
import '../../features/sync_backup/presentation/sync_backup_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/repairs_warranty/presentation/repairs_warranty_screen.dart';

/// Phase 5 task: add role-based redirect logic in `redirect:` once
/// Phase 6 (auth) permissions are implemented.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/billing', builder: (context, state) => const BillingScreen()),
      GoRoute(path: '/inventory', builder: (context, state) => const InventoryScreen()),
      GoRoute(path: '/purchase', builder: (context, state) => const PurchaseScreen()),
      GoRoute(path: '/sales', builder: (context, state) => const SalesScreen()),
      GoRoute(path: '/accounting', builder: (context, state) => const AccountingScreen()),
      GoRoute(path: '/gst', builder: (context, state) => const GstScreen()),
      GoRoute(path: '/reports', builder: (context, state) => const ReportsScreen()),
      GoRoute(path: '/users-roles', builder: (context, state) => const UsersRolesScreen()),
      GoRoute(path: '/sync-backup', builder: (context, state) => const SyncBackupScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      GoRoute(path: '/repairs-warranty', builder: (context, state) => const RepairsWarrantyScreen()),
    ],
  );
}
