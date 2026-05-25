import '../entities/message.dart';
import '../repositories/chat_repository.dart';

class WatchMessagesUseCase {
  WatchMessagesUseCase(this._repository);
  final ChatRepository _repository;

  Stream<Message> call() => _repository.watchIncomingMessages();
}
