import '../../core/constants/app_constants.dart';
import '../../core/utils/result.dart';
import '../entities/message.dart';
import '../repositories/chat_repository.dart';

class FetchMessagesUseCase {
  FetchMessagesUseCase(this._repository);
  final ChatRepository _repository;

  Future<Result<List<Message>>> call(int page) {
    return _repository.fetchMessages(
      page: page,
      pageSize: AppConstants.messagePageSize,
    );
  }
}
