import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/core/utils/auth_role_utils.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';
import 'package:ecommerce_app_1/features/merchant/presentation/screens/merchant_shell_screen.dart';

/// Picks customer marketplace shell vs merchant portal from saved session + auth state.
class RoleAwareHome extends ConsumerStatefulWidget {
  const RoleAwareHome({super.key});

  /// Splash / cold start: use persisted token role before Riverpod auth finishes.
  static Future<Widget> forColdStart({
    required bool hasToken,
    required bool onboardingCompleted,
    required Widget onboardingScreen,
  }) async {
    if (!hasToken && !onboardingCompleted) {
      return onboardingScreen;
    }
    if (hasToken && await TokenService.isMerchant()) {
      return const MerchantShellScreen();
    }
    return const HomePage();
  }

  @override
  ConsumerState<RoleAwareHome> createState() => _RoleAwareHomeState();
}

class _RoleAwareHomeState extends ConsumerState<RoleAwareHome> {
  late final Future<bool> _persistedMerchant;

  @override
  void initState() {
    super.initState();
    _persistedMerchant = TokenService.isMerchant();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    if (auth.hasValue && auth.value != null && isMerchantRole(auth.value!.role)) {
      return const MerchantShellScreen();
    }

    if (auth.isLoading || auth.isRefreshing) {
      return FutureBuilder<bool>(
        future: _persistedMerchant,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _SessionBootstrapLoader();
          }
          if (snapshot.data == true) {
            return const MerchantShellScreen();
          }
          if (auth.isLoading) {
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
