import '../models/user_model.dart';
import '../services/auth_api_service.dart';

class AuthRepository {
  final AuthApiService _apiService;

  AuthRepository(this._apiService);

  Future<User> login(String email, String password, {String? role}) =>
      _apiService.login(email: email, password: password, role: role);

  Future<User> loginWithGoogle({
    String? idToken,
    String? accessToken,
    String? email,
    String? firstname,
    String? lastname,
    String? photoUrl,
    String? role,
  }) =>
      _apiService.loginWithGoogle(
        idToken: idToken,
        accessToken: accessToken,
        email: email,
        firstname: firstname,
        lastname: lastname,
        photoUrl: photoUrl,
        role: role,
      );

  Future<void> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String mobile,
    String role = 'user',
    String? storeName,
  }) =>
      _apiService.register(
        firstname: firstname,
        lastname: lastname,
        email: email,
        password: password,
        mobile: mobile,
        role: role,
        storeName: storeName,
      );

  Future<void> verifyEmail(String email, String otp) =>
      _apiService.verifyEmail(email: email, otp: otp);

  Future<Map<String, dynamic>> forgotPassword(String email, {String? role}) =>
      _apiService.forgotPassword(email: email, role: role);

  Future<String> verifyOtp(String email, String otp) =>
      _apiService.verifyOtp(email: email, otp: otp);

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? otp,
    String? resetToken,
  }) =>
      _apiService.resetPassword(
        email: email,
        newPassword: newPassword,
        otp: otp,
        resetToken: resetToken,
      );

  Future<void> requestPinChangeOtp() => _apiService.requestPinChangeOtp();

  Future<void> changePin({
    required String newPin,
    String? otp,
    String? oldPin,
  }) =>
      _apiService.changePin(newPin: newPin, otp: otp, oldPin: oldPin);

  Future<void> logout() => _apiService.logout();
}
