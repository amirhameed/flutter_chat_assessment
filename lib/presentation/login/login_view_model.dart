import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';

enum LoginStep { phone, otp }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required SendOtpUseCase sendOtp,
    required VerifyOtpUseCase verifyOtp,
  })  : _sendOtp = sendOtp,
        _verifyOtp = verifyOtp;

  final SendOtpUseCase _sendOtp;
  final VerifyOtpUseCase _verifyOtp;

  LoginStep step = LoginStep.phone;
  bool isLoading = false;
  String? errorMessage;
  String phone = AppConstants.defaultTestPhone;
  String otp = AppConstants.defaultTestOtp;
  User? authenticatedUser;

  void updatePhone(String value) {
    phone = value;
    errorMessage = null;
    notifyListeners();
  }

  void updateOtp(String value) {
    otp = value;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> sendOtpCode() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final result = await _sendOtp(phone);
    isLoading = false;

    switch (result) {
      case Success():
        step = LoginStep.otp;
        notifyListeners();
        return true;
      case Error(:final failure):
        errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> verifyAndContinue() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final result = await _verifyOtp(phone: phone, otp: otp);
    isLoading = false;

    switch (result) {
      case Success(:final value):
        authenticatedUser = value;
        notifyListeners();
        return true;
      case Error(:final failure):
        errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void backToPhone() {
    step = LoginStep.phone;
    errorMessage = null;
    notifyListeners();
  }
}
