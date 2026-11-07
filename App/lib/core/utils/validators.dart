/// Common form validators used throughout the app.
class Validators {
  Validators._();

  static bool isValidEmail(String value) {
    const emailPattern =
        r"^[a-zA-Z0-9.!#%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$";
    return RegExp(emailPattern).hasMatch(value.trim());
  }

  static bool isValidPhone(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    return cleaned.length >= 7 && cleaned.length <= 15;
  }

  static bool isValidCardNumber(String value) {
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length < 12 || cleaned.length > 19) return false;
    // Luhn algorithm (basic implementation)
    int sum = 0;
    bool alternate = false;

    for (int i = cleaned.length - 1; i >= 0; i--) {
      int digit = int.tryParse(cleaned[i]) ?? 0;
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }
}
