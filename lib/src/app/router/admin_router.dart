import 'package:go_router/go_router.dart';

import '../../core/session/session_controller.dart';
import '../../features/access/presentation/login_page.dart';
import '../../features/categories/presentation/categories_page.dart';
import '../../features/accounts/presentation/accounts_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/settings/presentation/general_settings_page.dart';
import '../../features/memberships/presentation/memberships_page.dart';
import '../../features/reports/presentation/reports_page.dart';
import '../../features/provider_reviews/presentation/provider_reviews_page.dart';
import '../../features/reviews/presentation/reviews_page.dart';
import '../../features/lifecycle_admin/presentation/payments_page.dart';
import '../../features/localities/presentation/localities_page.dart';
import '../layout/admin_scaffold.dart';

GoRouter createAdminRouter(AdminSession session) => GoRouter(
  initialLocation: '/login',
  refreshListenable: session,
  redirect: (context, state) {
    if (session.isChecking) return null;
    final isLogin = state.matchedLocation == '/login';
    if (!session.isAuthenticated && !isLogin) return '/login';
    if (session.isAuthenticated && isLogin) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    ShellRoute(
      builder: (context, state, child) =>
          AdminScaffold(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(
          path: '/settings',
          builder: (context, state) => const GeneralSettingsPage(),
        ),
        GoRoute(path: '/', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsPage(),
        ),
        GoRoute(
          path: '/categories',
          builder: (context, state) => const CategoriesPage(),
        ),
        GoRoute(
          path: '/accounts',
          builder: (context, state) => AccountsPage(
            initialAccountType: state.uri.queryParameters['accountType'],
          ),
        ),
        GoRoute(
          path: '/provider-reviews',
          builder: (context, state) => const ProviderReviewsPage(),
        ),
        GoRoute(
          path: '/review-disputes',
          builder: (context, state) => const ReviewDisputesPage(),
        ),
        GoRoute(
          path: '/payments',
          builder: (context, state) => const PaymentsPage(),
        ),
        GoRoute(
          path: '/localities',
          builder: (context, state) => const LocalitiesPage(),
        ),
        GoRoute(
          path: '/memberships',
          builder: (context, state) => const MembershipsPage(),
        ),
      ],
    ),
  ],
);
