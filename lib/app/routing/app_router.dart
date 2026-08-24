import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/view_models/auth_session_view_model.dart';
import '../../features/auth/presentation/view_models/login_view_model.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/leads/presentation/screens/leads_screen.dart';
import '../shell/app_shell.dart';
import 'app_routes.dart';

GoRouter createAppRouter(AuthSessionViewModel authSession) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authSession,
    redirect: (context, state) {
      final status = authSession.status;

      final isLoginRoute = state.matchedLocation == AppRoutes.login;

      if (status == AuthStatus.checking) {
        return null;
      }

      if (status == AuthStatus.unauthenticated) {
        return isLoginRoute ? null : AppRoutes.login;
      }

      if (status == AuthStatus.authenticated && isLoginRoute) {
        return AppRoutes.home;
      }

      return null;
    },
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
}
