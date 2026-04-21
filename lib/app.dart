import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/theme_notifier.dart';
import 'core/routes/app_routes.dart';
import 'features/admin/admin_guard.dart';
import 'features/admin/screens/admin_alerts_screen.dart';
import 'features/admin/screens/admin_conversions_screen.dart';
import 'features/admin/screens/admin_dashboard_screen.dart';
import 'features/admin/screens/admin_feedback_screen.dart';
import 'features/admin/screens/admin_users_screen.dart';
import 'features/alerts/screens/alerts_screen.dart';
import 'features/auth/screens/history_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/auth/screens/profile_screen.dart'; // ← keep only this one
import 'features/chatbot/models/screens/chatbot_screen.dart';
import 'features/conversion/screens/conversion_screen.dart';
import 'features/currencies/screens/currency_list_screen.dart';
import 'features/exchange_info/screens/exchange_info_screen.dart';
import 'features/feedback/screen/feedback_screen.dart';
import 'features/help/screens/help_center_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/home/screens/profile_screen.dart';
import 'features/news/screens/news_screen.dart';
import 'features/notifications/screens/notification_preferences_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/splash/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return MaterialApp(
      title: 'CurrenSee',
      debugShowCheckedModeBanner: false,
      themeMode: themeNotifier.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // ── Light theme ───────────────────────────────────
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A73E8),
        brightness: Brightness.light,
        useMaterial3: true,
        // Removed hardcoded scaffoldBackgroundColor, uses default from ThemeData
        appBarTheme: const AppBarTheme(
          // Removed hardcoded backgroundColor, uses Theme.of(context).appBarTheme.backgroundColor
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      // ── Dark theme ────────────────────────────────────
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A73E8),
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1E2330), // ← dark blue-grey
        cardColor: const Color(0xFF262D3F),               // ← card slightly lighter
        dividerColor: const Color(0xFF3A4257),             // ← subtle divider
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A73E8),              // ← always blue
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash:        (context) => const SplashScreen(),
        AppRoutes.home:          (context) => const HomeScreen(),
        AppRoutes.login:         (context) => const LoginScreen(),
        AppRoutes.signup:        (context) => const SignupScreen(),
        AppRoutes.profile:       (context) => const ProfileScreen(),
        AppRoutes.conversion:    (context) => const ConversionScreen(),
        AppRoutes.history:       (context) => const HistoryScreen(),
        AppRoutes.news:          (context) => const NewsScreen(),
        AppRoutes.currencies:    (context) => const CurrencyListScreen(),
        AppRoutes.exchangeInfo:  (context) => const ExchangeInfoScreen(),
        AppRoutes.alerts:        (context) => const AlertsScreen(),
        AppRoutes.helpCenter:    (context) => const HelpCenterScreen(),
        AppRoutes.notifications: (context) => const NotificationPreferencesScreen(),
        AppRoutes.settings:      (context) => const SettingsScreen(),
        AppRoutes.feedback:      (context) => const FeedbackScreen(),
        AppRoutes.chatbot: (context) => const ChatbotScreen(),


        // ── Admin routes — protected by AdminGuard ────────────
        AppRoutes.adminDashboard: (context) => const AdminGuard(
          child: AdminDashboardScreen(),
        ),
        AppRoutes.adminUsers: (context) => const AdminGuard(
          child: AdminUsersScreen(),
        ),
        AppRoutes.adminConversions: (context) => const AdminGuard(
          child: AdminConversionsScreen(),
        ),
        AppRoutes.adminAlerts: (context) => const AdminGuard(
          child: AdminAlertsScreen(),
        ),
        AppRoutes.adminFeedback: (context) => const AdminGuard(
          child: AdminFeedbackScreen(),
        ),


      },
    );
  }
}