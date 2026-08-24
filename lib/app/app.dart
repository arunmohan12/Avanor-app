import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import '../core/storage/secure_storage.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/data/services/auth_service.dart';

import 'package:http/http.dart' as http;

import '../features/auth/data/services/api_auth_service.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';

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

        ProxyProvider2<AuthService, SecureStorage, AuthRepository>(
          update: (_, authService, secureStorage, _) {
            return AuthRepository(authService, secureStorage);
          },
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Avanor',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
      ),
    );
  }
}
