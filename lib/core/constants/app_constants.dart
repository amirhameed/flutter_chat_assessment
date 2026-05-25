/// Test credentials for mock OTP login (see assessment notes).
class AppConstants {
  static const int messagePageSize = 20;

  /// Map of normalized phone digits -> OTP code.
  static const Map<String, String> testPhoneOtps = {
    '15550001001': '123456',
    '15550001002': '654321',
    '15550001003': '111111',
  };

  static const String defaultTestPhone = '+1 555 000 1001';
  static const String defaultTestOtp = '123456';
}
