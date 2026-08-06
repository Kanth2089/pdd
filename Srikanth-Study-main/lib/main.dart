import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core imports
import 'core/constants/firebase_config.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_colors.dart';
import 'core/localization/language_provider.dart';
import 'core/services/notification_service.dart';

// Presentation Providers
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/timetable/presentation/providers/timetable_provider.dart';
import 'features/books/presentation/providers/books_provider.dart';
import 'features/exams/presentation/providers/exams_provider.dart';

// Screens
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/email_verification_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';

import 'core/constants/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load custom API server IP address from storage
  await ApiConfig.loadCustomIP();

  // Initialize notifications
  await NotificationService().init();

  // Explicitly force Firebase to be unavailable so the app only uses MySQL shared backend database
  FirebaseConfig.isFirebaseAvailable = false;

  runApp(const StudyTimetableApp());
}

class StudyTimetableApp extends StatelessWidget {
  const StudyTimetableApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TimetableProvider()),
        ChangeNotifierProvider(create: (_) => BooksProvider()),
        ChangeNotifierProvider(create: (_) => ExamsProvider()),
      ],
      child: Consumer2<LanguageProvider, AuthProvider>(
        builder: (context, langProvider, authProvider, child) {
          // Show splash/loading screen while checking auth state
          Widget homeScreen;
          if (authProvider.isLoading) {
            homeScreen = const _SplashScreen();
          } else if (authProvider.isAuthenticated) {
            if (authProvider.isEmailVerified) {
              homeScreen = const DashboardScreen();
            } else {
              homeScreen = const EmailVerificationScreen();
            }
          } else {
            homeScreen = const LoginScreen();
          }

          return MaterialApp(
            title: 'Study Timetable',
            theme: AppTheme.lightTheme,
            debugShowCheckedModeBanner: false,
            locale: langProvider.locale,
            navigatorKey: NotificationService.navigatorKey,
            home: homeScreen,
            routes: {
              '/login': (_) => const LoginScreen(),
              '/dashboard': (_) => const DashboardScreen(),
            },
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
