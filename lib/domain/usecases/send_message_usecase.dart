import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/message.dart';
import '../entities/user.dart';
import '../repositories/chat_repository.dart';

class SendMessageUseCase {
  SendMessageUseCase(this._repository);
  final ChatRepository _repository;

  Future<Result<Message>> call({
    required User user,
    String? text,
    String? imagePath,
  }) async {
    final trimmed = text?.trim() ?? '';
    if (trimmed.isEmpty && (imagePath == null || imagePath.isEmpty)) {
      return const Error(ValidationFailure('Message cannot be empty'));
    }
    return _repository.sendMessage(
      senderId: user.id,
      senderName: user.displayName,
      senderAvatarUrl: user.avatarUrl ?? '',
      text: trimmed.isEmpty ? '' : trimmed,
      imagePath: imagePath,
    );
  }
}
