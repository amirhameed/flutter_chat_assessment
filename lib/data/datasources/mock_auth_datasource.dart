import '../../core/constants/app_constants.dart';
import '../../core/utils/phone_validator.dart';

class MockAuthDataSource {
  String? _pendingPhone;

  Future<void> sendOtp(String phone) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final digits = PhoneValidator.normalize(phone);
    if (!AppConstants.testPhoneOtps.containsKey(digits)) {
      throw Exception(
        'Use a test phone: ${AppConstants.defaultTestPhone}',
      );
    }
    _pendingPhone = digits;
  }

  Future<String> verifyOtp({required String phone, required String otp}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final digits = PhoneValidator.normalize(phone);
    if (_pendingPhone != null && _pendingPhone != digits) {
      throw Exception('Send OTP for this phone number first');
    }
    final expected = AppConstants.testPhoneOtps[digits];
    if (expected == null) {
      throw Exception('Phone number is not registered for testing');
    }
    if (otp.trim() != expected) {
      throw Exception('Invalid OTP. Hint: $expected');
    }
    _pendingPhone = null;
    return digits;
  }
}
