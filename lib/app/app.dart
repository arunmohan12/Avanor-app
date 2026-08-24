import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../core/notifications/device_token_api_service.dart';
import '../core/notifications/local_notification_service.dart';
import '../core/notifications/push_notification_service.dart';
import '../core/storage/secure_storage.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/data/services/api_auth_service.dart';
import '../features/auth/data/services/auth_service.dart';
import '../features/auth/presentation/view_models/auth_session_view_model.dart';
import '../features/leads/data/repositories/lead_repository.dart';
import '../features/leads/data/services/api_lead_service.dart';
import '../features/leads/data/services/lead_service.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';

import 'dart:async';

import 'routing/app_routes.dart';
import '../core/launcher/external_launcher.dart';

class AvanorApp extends StatelessWidget {
  const AvanorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Secure storage
        Provider<FlutterSecureStorage>(
          create: (_) => const FlutterSecureStorage(),
        ),

        ProxyProvider<FlutterSecureStorage, SecureStorage>(
          update: (_, storage, _) {
            return SecureStorage(storage);
          },
        ),

        // HTTP client
        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        //External Launcher
        Provider<ExternalLauncher>(create: (_) => ExternalLauncher()),
        // Authentication
        ProxyProvider<http.Client, AuthService>(
          update: (_, client, _) {
            return ApiAuthService(client);
          },
        ),

        ProxyProvider2<AuthService, SecureStorage, AuthRepository>(
          update: (_, authService, secureStorage, _) {
            return AuthRepository(authService, secureStorage);
          },
        ),

        // Firebase messaging
        Provider<FirebaseMessaging>(create: (_) => FirebaseMessaging.instance),

        // Device-token API
        ProxyProvider<http.Client, DeviceTokenApiService>(
          update: (_, client, _) {
            return DeviceTokenApiService(client);
          },
        ),

        // Local notifications
        Provider<FlutterLocalNotificationsPlugin>(
          create: (_) => FlutterLocalNotificationsPlugin(),
        ),

        ProxyProvider<
          FlutterLocalNotificationsPlugin,
          LocalNotificationService
        >(
          update: (_, notifications, _) {
            return LocalNotificationService(notifications);
          },
        ),

        // Push notifications
        ProxyProvider4<
          FirebaseMessaging,
          DeviceTokenApiService,
          SecureStorage,
          LocalNotificationService,
          PushNotificationService
        >(
          update:
              (
                _,
                messaging,
                deviceTokenApiService,
                secureStorage,
                localNotificationService,
                previous,
              ) {
                return previous ??
                    PushNotificationService(
                      messaging,
                      deviceTokenApiService,
                      secureStorage,
                      localNotificationService,
                    );
              },
          dispose: (_, service) {
            service.dispose();
          },
        ),

        // Authentication session
        ChangeNotifierProvider<AuthSessionViewModel>(
          create: (context) => AuthSessionViewModel(
            context.read<AuthRepository>(),
            context.read<PushNotificationService>(),
          )..initialize(),
        ),

        // Leads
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

  StreamSubscription<int>? _leadTapSubscription;
  AuthSessionViewModel? _authSession;
  int? _pendingLeadId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final authSession = context.read<AuthSessionViewModel>();

    _router ??= createAppRouter(authSession);

    if (_authSession != authSession) {
      _authSession?.removeListener(_handleAuthStatusChanged);

      _authSession = authSession;
      _authSession!.addListener(_handleAuthStatusChanged);
    }

    final pushNotificationService = context.read<PushNotificationService>();

    _leadTapSubscription ??= pushNotificationService.leadTapStream.listen(
      _handleLeadNotificationTap,
    );

    final initialLeadId = pushNotificationService.takePendingLeadId();

    if (initialLeadId != null) {
      _handleLeadNotificationTap(initialLeadId);
    }
  }

  void _handleLeadNotificationTap(int leadId) {
    if (_authSession?.isAuthenticated != true) {
      _pendingLeadId = leadId;
      return;
    }

    _openLead(leadId);
  }

  void _handleAuthStatusChanged() {
    if (_authSession?.isAuthenticated != true) {
      return;
    }

    final leadId = _pendingLeadId;

    if (leadId == null) {
      return;
    }

    _pendingLeadId = null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _openLead(leadId);
    });
  }

  void _openLead(int leadId) {
    _router?.go(AppRoutes.leadDetail(leadId));
  }

  @override
  void dispose() {
    _leadTapSubscription?.cancel();

    _authSession?.removeListener(_handleAuthStatusChanged);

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
