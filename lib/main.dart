import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'core/app_export.dart';

import 'services/theme_service.dart';
import 'services/notification_service.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Services
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      debugPrint('Firebase Error: $e');
    }


    try {
      await ThemeService().init();
    } catch (e) {
      debugPrint('Theme Error: $e');
    }

    if (!kIsWeb) {
      try {
        await NotificationService().init();
      } catch (_) {}
    }

    // Orientation Lock
    if (!kIsWeb) {
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }

    runApp(const MyApp());
  }, (error, stack) {
    // Safely handle errors that might not be stringifiable or JS-compatible
    try {
      debugPrint('CRITICAL ERROR: ${error.toString()}');
    } catch (e) {
      debugPrint('CRITICAL ERROR: An unprintable error occurred.');
    }
    if (stack != null) debugPrint(stack.toString());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return ListenableBuilder(
          listenable: ThemeService(),
          builder: (context, _) {
            return MaterialApp(
              title: 'tabeeb',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeService().themeMode,
              debugShowCheckedModeBanner: false,
              initialRoute: AppRoutes.initial,
              routes: AppRoutes.routes,
            );
          },
        );
      },
    );
  }
}
