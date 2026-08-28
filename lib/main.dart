import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core imports
import 'core/constants/firebase_config.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/language_provider.dart';
import 'core/services/notification_service.dart';

// Presentation Providers
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/timetable/presentation/providers/timetable_provider.dart';
import 'features/books/presentation/providers/books_provider.dart';
import 'features/exams/presentation/providers/exams_provider.dart';
import 'features/admin/presentation/providers/admin_provider.dart';

import 'features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/dashboard/presentation/screens/settings_screen.dart';
import 'features/dashboard/presentation/screens/analytics_screen.dart';
import 'features/timetable/presentation/screens/timetable_screen.dart';
import 'features/books/presentation/screens/books_screen.dart';
import 'features/exams/presentation/screens/exams_list_screen.dart';
import 'features/dashboard/presentation/screens/ai_chatbot_screen.dart' as full_chatbot;
import 'core/constants/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load custom API server IP address from storage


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
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: Consumer2<LanguageProvider, AuthProvider>(
        builder: (context, langProvider, authProvider, child) {
          // Show splash/loading screen while checking auth state
          Widget homeScreen;
          if (authProvider.isLoading) {
            homeScreen = const _SplashScreen();
          } else if (authProvider.isAuthenticated) {
            if (authProvider.currentUser?.uid == 'admin_uid_20') {
              homeScreen = const AdminDashboardScreen();
            } else {
              homeScreen = const DashboardScreen();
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
              '/timetable': (_) => const TimetableScreen(),
              '/books': (_) => const BooksScreen(),
              '/exams': (_) => const ExamsListScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/progress': (_) => const AnalyticsScreen(),
              '/chatbot': (_) => const full_chatbot.AiChatbotScreen(),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.menu_book_rounded, size: 64, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            const Text(
              "StudyTime",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Your intelligent study companion",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
