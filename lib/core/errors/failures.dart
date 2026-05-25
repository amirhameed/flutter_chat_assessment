sealed class Failure {
  const Failure(this.message);
  final String message;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class ChatFailure extends Failure {
  const ChatFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}
