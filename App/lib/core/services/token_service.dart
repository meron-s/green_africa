import 'package:shared_preferences/shared_preferences.dart';

class TokenService {
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';
  static const _userFirstnameKey = 'user_firstname';
  static const _userLastnameKey = 'user_lastname';
  static const _userEmailKey = 'user_email';
  static const _userMobileKey = 'user_mobile';
  static const _userRoleKey = 'user_role';
  static const _userStoreNameKey = 'user_store_name';
  static const _onboardingCompletedKey = 'onboarding_completed';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveUserId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<void> saveUserData({
    required String id,
    required String firstname,
    required String lastname,
    required String email,
    required String mobile,
    required String role,
    required String token,
    String? storeName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userIdKey, id);
    await prefs.setString(_userFirstnameKey, firstname);
    await prefs.setString(_userLastnameKey, lastname);
    await prefs.setString(_userEmailKey, email);
    await prefs.setString(_userMobileKey, mobile);
    final normalizedRole = role.trim().toLowerCase();
    await prefs.setString(_userRoleKey, normalizedRole);
    if (normalizedRole == 'merchant' && storeName != null && storeName.isNotEmpty) {
      await prefs.setString(_userStoreNameKey, storeName);
    } else if (normalizedRole != 'merchant') {
      await prefs.remove(_userStoreNameKey);
    }
  }

  static Future<void> saveStoreName(String storeName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userStoreNameKey, storeName);
  }

  static Future<void> updateProfileData({
    required String firstname,
    required String lastname,
    required String email,
    required String mobile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userFirstnameKey, firstname);
    await prefs.setString(_userLastnameKey, lastname);
    await prefs.setString(_userEmailKey, email);
    await prefs.setString(_userMobileKey, mobile);
  }

  static Future<String?> getStoreName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userStoreNameKey);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  static Future<bool> isMerchant() async {
    final role = await getUserRole();
    return role != null && role.trim().toLowerCase() == 'merchant';
  }

  static Future<bool> isCustomer() async {
    final role = await getUserRole();
    if (role == null || role.trim().isEmpty) return true;
    final r = role.trim().toLowerCase();
    return r == 'user' || r == 'customer';
  }

  static Future<Map<String, String>?> getSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;
    return {
      'id': prefs.getString(_userIdKey) ?? '',
      'firstname': prefs.getString(_userFirstnameKey) ?? '',
      'lastname': prefs.getString(_userLastnameKey) ?? '',
      'email': prefs.getString(_userEmailKey) ?? '',
      'mobile': prefs.getString(_userMobileKey) ?? '',
      'role': prefs.getString(_userRoleKey) ?? 'user',
      'storeName': prefs.getString(_userStoreNameKey) ?? '',
      'token': token,
    };
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userFirstnameKey);
    await prefs.remove(_userLastnameKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userMobileKey);
    await prefs.remove(_userRoleKey);
    await prefs.remove(_userStoreNameKey);
    // Note: onboarding_completed is NOT cleared here so users don't see onboarding again after logout
  }

  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> markOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, true);
  }

  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  static Future<void> clearOnboardingFlag() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_onboardingCompletedKey);
  }

  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
