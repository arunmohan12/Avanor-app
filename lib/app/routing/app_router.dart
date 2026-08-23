import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/leads/presentation/screens/leads_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../shell/app_shell.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String leads = '/leads';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.leads,
              builder: (context, state) => const LeadsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
