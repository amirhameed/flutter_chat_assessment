import '../entities/user.dart';
import '../../core/utils/result.dart';

abstract class AuthRepository {
  Future<Result<void>> sendOtp(String phone);
  Future<Result<User>> verifyOtp({required String phone, required String otp});
}
