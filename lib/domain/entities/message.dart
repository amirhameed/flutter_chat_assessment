class Message {
  const Message({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.senderAvatarUrl,
    required this.isOutgoing,
    required this.createdAt,
    this.imagePath,
    this.imageUrl,
  });

  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final String senderAvatarUrl;
  final bool isOutgoing;
  final DateTime createdAt;
  final String? imagePath;
  final String? imageUrl;

  bool get hasImage => imagePath != null || imageUrl != null;
}
