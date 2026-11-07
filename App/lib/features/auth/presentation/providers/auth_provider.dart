import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/auth/data/models/user_model.dart';
import 'package:ecommerce_app_1/features/auth/data/repository/auth_repository.dart';
import 'package:ecommerce_app_1/features/auth/data/services/auth_api_service.dart';

final authApiServiceProvider = Provider<AuthApiService>((ref) {
  return AuthApiService(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(authApiServiceProvider));
});

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    final data = await TokenService.getSavedUserData();
    if (data == null) return null;
    return User(
      id: data['id']!,
      firstname: data['firstname']!,
      lastname: data['lastname']!,
      email: data['email']!,
      mobile: data['mobile']!,
      role: data['role']!,
      token: data['token']!,
    );
  }

  Future<void> login({required String email, required String password, String? role}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).login(email, password, role: role),
    );
  }

  Future<void> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String mobile,
    String role = 'user',
    String? storeName,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).register(
            firstname: firstname,
            lastname: lastname,
            email: email,
            password: password,
            mobile: mobile,
            role: role,
            storeName: storeName,
          );
      return null;
    });
  }

  Future<void> verifyEmail(String email, String otp) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).verifyEmail(email, otp);
      return null;
    });
  }

  Future<Map<String, dynamic>> forgotPassword(String email, {String? role}) async {
    return await ref.read(authRepositoryProvider).forgotPassword(email, role: role);
  }

  Future<String> verifyOtp(String email, String otp) async {
    return await ref.read(authRepositoryProvider).verifyOtp(email, otp);
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? otp,
    String? resetToken,
  }) async {
    await ref.read(authRepositoryProvider).resetPassword(
          email: email,
          newPassword: newPassword,
          otp: otp,
          resetToken: resetToken,
        );
  }

  Future<void> requestPinChangeOtp() async {
    await ref.read(authRepositoryProvider).requestPinChangeOtp();
  }

  Future<void> changePin({
    required String newPin,
    String? otp,
    String? oldPin,
  }) async {
    await ref.read(authRepositoryProvider).changePin(
          newPin: newPin,
          otp: otp,
          oldPin: oldPin,
        );
  }

  Future<User?> signInWithGoogle({String? role}) async {
    state = const AsyncValue.loading();
    try {
      final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'];
      final serverClientId = dotenv.env['GOOGLE_SERVER_CLIENT_ID'];

      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: kIsWeb
            ? ((webClientId != null && webClientId.isNotEmpty && !webClientId.startsWith('demo-'))
                ? webClientId
                : null)
            : null,
        serverClientId: !kIsWeb
            ? ((serverClientId != null && serverClientId.isNotEmpty && !serverClientId.startsWith('demo-'))
                ? serverClientId
                : null)
            : null,
        scopes: ['email', 'profile'],
      );

      // Explicitly sign out previous session so Android Google Account chooser displays each time
      try {
        await googleSignIn.signOut();
      } catch (_) {}

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        // Sign in cancelled by user
        final previousData = await TokenService.getSavedUserData();
        if (previousData != null) {
          state = AsyncValue.data(User(
            id: previousData['id']!,
            firstname: previousData['firstname']!,
            lastname: previousData['lastname']!,
            email: previousData['email']!,
            mobile: previousData['mobile']!,
            role: previousData['role']!,
            token: previousData['token']!,
          ));
        } else {
          state = const AsyncValue.data(null);
        }
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      final nameParts = (googleUser.displayName ?? '').trim().split(' ');
      final firstname = nameParts.isNotEmpty && nameParts.first.isNotEmpty ? nameParts.first : 'Google';
      final lastname = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'User';

      final user = await ref.read(authRepositoryProvider).loginWithGoogle(
            idToken: idToken,
            accessToken: accessToken,
            email: googleUser.email,
            firstname: firstname,
            lastname: lastname,
            photoUrl: googleUser.photoUrl,
            role: role,
          );

      state = AsyncValue.data(user);
      return user;
    } catch (e, st) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }
    } catch (_) {}
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncValue.data(null);
  }

  Future<void> refreshUser() async {
    final data = await TokenService.getSavedUserData();
    if (data == null) {
      state = const AsyncValue.data(null);
      return;
    }
    state = AsyncValue.data(User(
      id: data['id']!,
      firstname: data['firstname']!,
      lastname: data['lastname']!,
      email: data['email']!,
      mobile: data['mobile']!,
      role: data['role']!,
      token: data['token']!,
    ));
  }

  bool get isLoggedIn => state.value != null;
}

final isLoggedInProvider = FutureProvider<bool>((ref) => TokenService.hasToken());
