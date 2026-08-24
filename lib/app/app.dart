import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../core/storage/secure_storage.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/data/services/api_auth_service.dart';
import '../features/auth/data/services/auth_service.dart';
import '../features/auth/presentation/view_models/auth_session_view_model.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';

import '../features/leads/data/repositories/lead_repository.dart';
import '../features/leads/data/services/api_lead_service.dart';
import '../features/leads/data/services/lead_service.dart';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/notifications/push_notification_service.dart';
import '../core/notifications/device_token_api_service.dart';

class AvanorApp extends StatelessWidget {
  const AvanorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FlutterSecureStorage>(
          create: (_) => const FlutterSecureStorage(),
        ),

        ProxyProvider<FlutterSecureStorage, SecureStorage>(
          update: (_, storage, _) {
            return SecureStorage(storage);
          },
        ),

        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),

        ProxyProvider<http.Client, AuthService>(
          update: (_, client, _) {
            return ApiAuthService(client);
          },
        ),
        ProxyProvider<http.Client, DeviceTokenApiService>(
          update: (_, client, _) {
            return DeviceTokenApiService(client);
          },
        ),
        Provider<FirebaseMessaging>(create: (_) => FirebaseMessaging.instance),
        ProxyProvider3<
          FirebaseMessaging,
          DeviceTokenApiService,
          SecureStorage,
          PushNotificationService
        >(
          update:
              (_, messaging, deviceTokenApiService, secureStorage, previous) {
                return previous ??
                    PushNotificationService(
                      messaging,
                      deviceTokenApiService,
                      secureStorage,
                    );
              },
          dispose: (_, service) {
            service.dispose();
          },
        ),
        ProxyProvider2<AuthService, SecureStorage, AuthRepository>(
          update: (_, authService, secureStorage, _) {
            return AuthRepository(authService, secureStorage);
          },
        ),

        ChangeNotifierProvider<AuthSessionViewModel>(
          create: (context) => AuthSessionViewModel(
            context.read<AuthRepository>(),
            context.read<PushNotificationService>(),
          )..initialize(),
        ),

        ProxyProvider<http.Client, LeadService>(
          update: (_, client, _) {
            return ApiLeadService(client);
          },
        ),

        ProxyProvider2<LeadService, SecureStorage, LeadRepository>(
          update: (_, leadService, secureStorage, _) {
            return LeadRepository(leadService, secureStorage);
          },
        ),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  GoRouter? _router;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _router ??= createAppRouter(context.read<AuthSessionViewModel>());
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Avanor',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router!,
    );
  }
}
