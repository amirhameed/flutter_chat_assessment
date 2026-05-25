import '../../core/errors/failures.dart';
import '../../core/utils/phone_validator.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/mock_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);
  final MockAuthDataSource _dataSource;

  @override
  Future<Result<void>> sendOtp(String phone) async {
    try {
      await _dataSource.sendOtp(phone);
      return const Success(null);
    } catch (e) {
      return Error(AuthFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  @override
  Future<Result<User>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      await _dataSource.verifyOtp(phone: phone, otp: otp);
      final user = User(
        id: 'current_user',
        phone: PhoneValidator.normalize(phone),
        displayName: 'You',
        avatarUrl: 'https://i.pravatar.cc/150?img=68',
      );
      return Success(user);
    } catch (e) {
      return Error(AuthFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
