import '../../core/utils/phone_validator.dart';
import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUseCase {
  VerifyOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<User>> call({required String phone, required String otp}) async {
    final phoneError = PhoneValidator.validatePhone(phone);
    if (phoneError != null) {
      return Error(ValidationFailure(phoneError));
    }
    final otpError = PhoneValidator.validateOtp(otp);
    if (otpError != null) {
      return Error(ValidationFailure(otpError));
    }
    return _repository.verifyOtp(phone: phone, otp: otp);
  }
}
