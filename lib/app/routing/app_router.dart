import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/leads/presentation/screens/leads_screen.dart';
import '../shell/app_shell.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String leads = '/leads';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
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
