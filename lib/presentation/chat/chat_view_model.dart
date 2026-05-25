import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/image_attachment_service.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/fetch_messages_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/watch_messages_usecase.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel({
    required User user,
    required FetchMessagesUseCase fetchMessages,
    required SendMessageUseCase sendMessage,
    required WatchMessagesUseCase watchMessages,
    required ImageAttachmentService imageService,
  })  : _user = user,
        _fetchMessages = fetchMessages,
        _sendMessage = sendMessage,
        _watchMessages = watchMessages,
        _imageService = imageService;

  final User _user;
  final FetchMessagesUseCase _fetchMessages;
  final SendMessageUseCase _sendMessage;
  final WatchMessagesUseCase _watchMessages;
  final ImageAttachmentService _imageService;

  final List<Message> messages = [];
  int _page = 0;
  bool hasMore = true;
  bool isLoadingInitial = false;
  bool isLoadingOlder = false;
  bool isSending = false;
  String? errorMessage;
  String draftText = '';
  String? pendingImagePath;

  StreamSubscription<Message>? _incomingSub;

  User get user => _user;

  Future<void> initialize() async {
    isLoadingInitial = true;
    notifyListeners();
    await _loadPage(reset: true);
    _incomingSub = _watchMessages().listen(_onIncomingMessage);
    isLoadingInitial = false;
    notifyListeners();
  }

  void _onIncomingMessage(Message message) {
    if (messages.any((m) => m.id == message.id)) return;
    messages.insert(0, message);
    notifyListeners();
  }

  Future<void> loadOlderMessages() async {
    if (isLoadingOlder || !hasMore || isLoadingInitial) return;
    isLoadingOlder = true;
    errorMessage = null;
    notifyListeners();

    _page += 1;
    final result = await _fetchMessages(_page);

    isLoadingOlder = false;
    switch (result) {
      case Success(:final value):
        if (value.isEmpty) {
          hasMore = false;
        } else {
          messages.addAll(value);
        }
        notifyListeners();
      case Error(:final failure):
        _page -= 1;
        errorMessage = failure.message;
        notifyListeners();
    }
  }

  Future<void> _loadPage({required bool reset}) async {
    if (reset) {
      _page = 0;
      hasMore = true;
      messages.clear();
    }

    final result = await _fetchMessages(_page);
    switch (result) {
      case Success(:final value):
        if (value.isEmpty) {
          hasMore = false;
        } else {
          messages.addAll(value);
        }
      case Error(:final failure):
        errorMessage = failure.message;
    }
  }

  void updateDraft(String value) {
    draftText = value;
    notifyListeners();
  }

  void clearPendingImage() {
    pendingImagePath = null;
    notifyListeners();
  }

  Future<void> pickImageFromGallery() async {
    final result = await _imageService.pickFromGallery();
    _handlePickResult(result);
  }

  Future<void> pickImageFromCamera() async {
    final result = await _imageService.pickFromCamera();
    _handlePickResult(result);
  }

  void _handlePickResult(Result<String> result) {
    switch (result) {
      case Success(:final value):
        pendingImagePath = value;
        errorMessage = null;
      case Error(:final failure):
        errorMessage = failure.message;
    }
    notifyListeners();
  }

  Future<void> sendCurrentMessage() async {
    if (isSending) return;
    final text = draftText.trim();
    final image = pendingImagePath;
    if (text.isEmpty && image == null) return;

    isSending = true;
    errorMessage = null;
    notifyListeners();

    final result = await _sendMessage(
      user: _user,
      text: text.isEmpty ? null : text,
      imagePath: image,
    );

    isSending = false;
    switch (result) {
      case Success(:final value):
        messages.insert(0, value);
        draftText = '';
        pendingImagePath = null;
      case Error(:final failure):
        errorMessage = failure.message;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    super.dispose();
  }
}
