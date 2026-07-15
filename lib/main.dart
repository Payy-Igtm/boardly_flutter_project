import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:boardly_app/views/auth/login_screen.dart';
import 'package:boardly_app/views/shared/splash_screen.dart';
import 'package:boardly_app/views/shared/main_navigation_screen.dart';
import 'package:boardly_app/views/shared/notifications_screen.dart';
import 'package:boardly_app/views/shared/profile_screen.dart';
import 'package:boardly_app/core/theme/app_theme.dart';
import 'package:boardly_app/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Inisialisasi Firebase multi-platform (Android, iOS, Web, macOS, Windows)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init error atau dijalankan tanpa kredensial: $e");
  }

  runApp(
    const ProviderScope(
      child: BoardlyApp(),
    ),
  );
}

class BoardlyApp extends StatelessWidget {
  const BoardlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Boardly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const MainNavigationScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
