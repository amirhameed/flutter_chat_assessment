import '../entities/message.dart';
import '../../core/utils/result.dart';

abstract class ChatRepository {
  /// Returns a page of messages ordered newest-first (index 0 = latest).
  Future<Result<List<Message>>> fetchMessages({
    required int page,
    required int pageSize,
  });

  Future<Result<Message>> sendMessage({
    required String senderId,
    required String senderName,
    required String senderAvatarUrl,
    String? text,
    String? imagePath,
  });

  Stream<Message> watchIncomingMessages();
  void dispose();
}
