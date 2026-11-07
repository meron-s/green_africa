/// Normalized role checks shared across navigation and auth UI.
bool isMerchantRole(String? role) {
  final normalized = role?.trim().toLowerCase() ?? '';
  return normalized == 'merchant';
}

bool isCustomerRole(String? role) {
  final normalized = role?.trim().toLowerCase() ?? '';
  if (normalized.isEmpty) return true;
  return normalized == 'user' || normalized == 'customer';
}
