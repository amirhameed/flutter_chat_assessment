import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_chat_assessment/core/utils/phone_validator.dart';

void main() {
  test('validates phone and OTP', () {
    expect(PhoneValidator.validatePhone(''), isNotNull);
    expect(PhoneValidator.validatePhone('+1 555 000 1001'), isNull);
    expect(PhoneValidator.validateOtp('12345'), isNotNull);
    expect(PhoneValidator.validateOtp('123456'), isNull);
  });

  test('normalizes phone digits', () {
    expect(
      PhoneValidator.normalize('+1 (555) 000-1001'),
      '15550001001',
    );
  });
}
