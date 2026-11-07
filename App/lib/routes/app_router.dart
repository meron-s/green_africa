import 'package:flutter/material.dart';

import 'package:ecommerce_app_1/core/widgets/role_aware_home.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/signup_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:ecommerce_app_1/features/profile/presentation/screens/auth_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/chat_gatekeeper_screen.dart';

class AppRouter {
  AppRouter._();

  // Route Name Constants
  static const String home = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String profileGatekeeper = '/profile-gatekeeper';
  static const String chatGatekeeper = '/chat-gatekeeper';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      
      // Home Page
      case home:
        return MaterialPageRoute(builder: (_) => const RoleAwareHome());

      // Auth Screens
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

      // Gatekeeper Screens (Protected Routes)
      case profileGatekeeper:
        return MaterialPageRoute(builder: (_) => const AuthGatekeeperScreen());

      case chatGatekeeper:
        return MaterialPageRoute(builder: (_) => const ChatGatekeeperScreen());

      // 404 - Page Not Found
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Page not found')),
            body: Center(
              child: Text(
                'No route defined for ${settings.name}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        );
    }
  }
}