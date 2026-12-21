import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Gerçek Firebase yapılandırması (google-services.json / firebase_options.dart)
  // henüz projeye eklenmediğinde uygulamanın çökmeden dürüst kurulum durumu
  // gösterebilmesi için güvenli başlatma kontrolü yapılır.
  var isFirebaseConfigured = false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    isFirebaseConfigured = Firebase.apps.isNotEmpty;
  } catch (_) {
    isFirebaseConfigured = false;
  }

  runApp(
    ProviderScope(
      child: ButcemApp(isFirebaseConfigured: isFirebaseConfigured),
    ),
  );
}

class ButcemApp extends StatelessWidget {
  const ButcemApp({
    super.key,
    required this.isFirebaseConfigured,
  });

  final bool isFirebaseConfigured;

  @override
  Widget build(BuildContext context) {
    final router = createAppRouter(isFirebaseConfigured: isFirebaseConfigured);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
