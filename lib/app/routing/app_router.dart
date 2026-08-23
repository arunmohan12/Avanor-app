import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/view_models/login_view_model.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/leads/presentation/screens/leads_screen.dart';
import '../shell/app_shell.dart';
import 'app_routes.dart';
import '../../features/auth/data/repositories/auth_repository.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) {
        return ChangeNotifierProvider(
          create: (context) => LoginViewModel(context.read<AuthRepository>()),
          child: const LoginScreen(),
        );
      },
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
