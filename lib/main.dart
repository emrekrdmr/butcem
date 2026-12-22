import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/governance_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var isFirebaseConfigured = false;
  String? firebaseInitError;

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    isFirebaseConfigured = Firebase.apps.isNotEmpty;
  } catch (e) {
    isFirebaseConfigured = false;
    firebaseInitError = e.toString();
  }

  runApp(
    ProviderScope(
      child: ButcemApp(
        isFirebaseConfigured: isFirebaseConfigured,
        firebaseInitError: firebaseInitError,
      ),
    ),
  );
}

class ButcemApp extends ConsumerWidget {
  const ButcemApp({
    super.key,
    required this.isFirebaseConfigured,
    this.firebaseInitError,
  });

  final bool isFirebaseConfigured;
  final String? firebaseInitError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(
      appRouterProvider((
        isConfigured: isFirebaseConfigured,
        initError: firebaseInitError,
      )),
    );

    final themeMode = isFirebaseConfigured
        ? ref.watch(appThemeModeProvider)
        : ThemeMode.system;

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
