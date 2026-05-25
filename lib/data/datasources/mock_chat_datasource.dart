import 'dart:async';
import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../domain/entities/message.dart';

class MockChatDataSource {
  MockChatDataSource() {
    _allMessages = _generateSeedMessages(75);
    _startIncomingSimulation();
  }

  final _uuid = const Uuid();
  final _random = Random();
  late final List<Message> _allMessages;
  final _incomingController = StreamController<Message>.broadcast();
  Timer? _incomingTimer;

  static const _contacts = [
    ('u_alice', 'Alice Chen', 'https://i.pravatar.cc/150?img=1'),
    ('u_bob', 'Bob Rivera', 'https://i.pravatar.cc/150?img=12'),
    ('u_cara', 'Cara Singh', 'https://i.pravatar.cc/150?img=32'),
  ];

  List<Message> _generateSeedMessages(int count) {
    final now = DateTime.now();
    return List.generate(count, (i) {
      final contact = _contacts[i % _contacts.length];
      final isOutgoing = i % 4 == 0;
      final hasImage = !isOutgoing && i % 11 == 0;
      return Message(
        id: 'seed_$i',
        text: hasImage
            ? 'Shared a photo'
            : _sampleTexts[i % _sampleTexts.length],
        senderId: isOutgoing ? 'current_user' : contact.$1,
        senderName: isOutgoing ? 'You' : contact.$2,
        senderAvatarUrl: isOutgoing
            ? 'https://i.pravatar.cc/150?img=68'
            : contact.$3,
        isOutgoing: isOutgoing,
        createdAt: now.subtract(Duration(minutes: (count - i) * 3)),
        imageUrl: hasImage ? 'https://picsum.photos/seed/$i/400/300' : null,
      );
    });
  }

  static const _sampleTexts = [
    'Hey, are we still on for the call?',
    'Just pushed the latest build.',
    'Can you review the PR when you get a chance?',
    'Looks good to me 👍',
    'Pagination should keep scroll position stable.',
    'Mock OTP login is wired up.',
  ];

  /// Newest messages first.
  List<Message> fetchPage({required int page, required int pageSize}) {
    final sorted = [..._allMessages]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start = page * pageSize;
    if (start >= sorted.length) return [];
    final end = (start + pageSize).clamp(0, sorted.length);
    return sorted.sublist(start, end);
  }

  Message sendMessage({
    required String senderId,
    required String senderName,
    required String senderAvatarUrl,
    String? text,
    String? imagePath,
  }) {
    final message = Message(
      id: _uuid.v4(),
      text: text ?? '',
      senderId: senderId,
      senderName: senderName,
      senderAvatarUrl: senderAvatarUrl,
      isOutgoing: true,
      createdAt: DateTime.now(),
      imagePath: imagePath,
    );
    _allMessages.add(message);
    return message;
  }

  void _startIncomingSimulation() {
    _incomingTimer = Timer.periodic(const Duration(seconds: 18), (_) {
      final contact = _contacts[_random.nextInt(_contacts.length)];
      final incoming = Message(
        id: _uuid.v4(),
        text: _incomingLines[_random.nextInt(_incomingLines.length)],
        senderId: contact.$1,
        senderName: contact.$2,
        senderAvatarUrl: contact.$3,
        isOutgoing: false,
        createdAt: DateTime.now(),
        imageUrl: _random.nextBool()
            ? 'https://picsum.photos/seed/${_random.nextInt(999)}/400/280'
            : null,
      );
      _allMessages.add(incoming);
      _incomingController.add(incoming);
    });
  }

  static const _incomingLines = [
    'Got it, thanks!',
    'On my way.',
    'Can you send the doc?',
    'New message just came in.',
  ];

  Stream<Message> watchIncoming() => _incomingController.stream;

  void dispose() {
    _incomingTimer?.cancel();
    _incomingController.close();
  }
}
