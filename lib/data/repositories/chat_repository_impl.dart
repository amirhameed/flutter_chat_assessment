import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/mock_chat_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._dataSource);
  final MockChatDataSource _dataSource;

  @override
  Future<Result<List<Message>>> fetchMessages({
    required int page,
    required int pageSize,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final messages =
          _dataSource.fetchPage(page: page, pageSize: pageSize);
      return Success(messages);
    } catch (e) {
      return Error(ChatFailure('Failed to load messages'));
    }
  }

  @override
  Future<Result<Message>> sendMessage({
    required String senderId,
    required String senderName,
    required String senderAvatarUrl,
    String? text,
    String? imagePath,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final message = _dataSource.sendMessage(
        senderId: senderId,
        senderName: senderName,
        senderAvatarUrl: senderAvatarUrl,
        text: text,
        imagePath: imagePath,
      );
      return Success(message);
    } catch (e) {
      return Error(ChatFailure('Failed to send message'));
    }
  }

  @override
  Stream<Message> watchIncomingMessages() => _dataSource.watchIncoming();

  @override
  void dispose() => _dataSource.dispose();
}
