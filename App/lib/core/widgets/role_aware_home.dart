import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';

/// Centralized marketplace shell.
class RoleAwareHome extends ConsumerWidget {
  const RoleAwareHome({super.key});

  /// Splash / cold start: check onboarding state.
  static Future<Widget> forColdStart({
    required bool hasToken,
    required bool onboardingCompleted,
    required Widget onboardingScreen,
  }) async {
    if (!hasToken && !onboardingCompleted) {
      return onboardingScreen;
    }
    return const HomePage();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    if (auth.isLoading || auth.isRefreshing) {
      return FutureBuilder<bool>(
        future: TokenService.hasToken(),
        builder: (context, tokenSnap) {
          if (tokenSnap.connectionState != ConnectionState.done) {
            return const _SessionBootstrapLoader();
          }
          if (tokenSnap.data == true) {
            return const _SessionBootstrapLoader();
          }
          return const HomePage();
        },
      );
    }

    return const HomePage();
  }
}

class _SessionBootstrapLoader extends StatelessWidget {
  const _SessionBootstrapLoader();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A2E1A),
      body: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Color(0xFF81C784),
        ),
      ),
    );
  }
}
