import '../core/services/image_attachment_service.dart';
import '../data/datasources/mock_auth_datasource.dart';
import '../data/datasources/mock_chat_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/chat_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/chat_repository.dart';
import '../domain/usecases/fetch_messages_usecase.dart';
import '../domain/usecases/send_message_usecase.dart';
import '../domain/usecases/send_otp_usecase.dart';
import '../domain/usecases/verify_otp_usecase.dart';
import '../domain/usecases/watch_messages_usecase.dart';
import '../presentation/chat/chat_view_model.dart';
import '../presentation/login/login_view_model.dart';
import '../domain/entities/user.dart';

class ServiceLocator {
  ServiceLocator._();
  static final ServiceLocator instance = ServiceLocator._();

  late final MockAuthDataSource _authDataSource;
  late final MockChatDataSource _chatDataSource;
  late final AuthRepository _authRepository;
  late final ChatRepository _chatRepository;
  late final ImageAttachmentService _imageService;

  void init() {
    _authDataSource = MockAuthDataSource();
    _chatDataSource = MockChatDataSource();
    _authRepository = AuthRepositoryImpl(_authDataSource);
    _chatRepository = ChatRepositoryImpl(_chatDataSource);
    _imageService = ImageAttachmentService();
  }

  LoginViewModel createLoginViewModel() => LoginViewModel(
        sendOtp: SendOtpUseCase(_authRepository),
        verifyOtp: VerifyOtpUseCase(_authRepository),
      );

  ChatViewModel createChatViewModel(User user) => ChatViewModel(
        user: user,
        fetchMessages: FetchMessagesUseCase(_chatRepository),
        sendMessage: SendMessageUseCase(_chatRepository),
        watchMessages: WatchMessagesUseCase(_chatRepository),
        imageService: _imageService,
      );

  void dispose() => _chatRepository.dispose();
}
