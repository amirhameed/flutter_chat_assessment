import '../../core/utils/phone_validator.dart';
import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class SendOtpUseCase {
  SendOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String phone) async {
    final error = PhoneValidator.validatePhone(phone);
    if (error != null) {
      return Error(ValidationFailure(error));
    }
    return _repository.sendOtp(phone);
  }
}
