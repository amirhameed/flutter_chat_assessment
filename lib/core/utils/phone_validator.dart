class PhoneValidator {
  /// Normalizes to digits only (e.g. +1 (555) 000-1001 -> 15550001001).
  static String normalize(String input) =>
      input.replaceAll(RegExp(r'\D'), '');

  static String? validatePhone(String phone) {
    final digits = normalize(phone);
    if (digits.isEmpty) {
      return 'Phone number is required';
    }
    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid phone number (10–15 digits)';
    }
    return null;
  }

  static String? validateOtp(String otp) {
    final trimmed = otp.trim();
    if (trimmed.isEmpty) {
      return 'OTP is required';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
      return 'OTP must be 6 digits';
    }
    return null;
  }
}
