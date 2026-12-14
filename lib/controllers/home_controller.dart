import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/domain/apis/chats_repository.dart';
import 'package:chat_gpt/domain/apis/configuration_repository.dart';
import 'package:chat_gpt/domain/models/chat.dart';
import 'package:chat_gpt/utils/provider.dart';

/// Everything the home screen needs: the signed-in user greeting, suggestion
/// chips, and the active chat.
class HomeController extends Controller {
  HomeController(
    this.configuration,
    this.chats,
    this.currentChat,
    this.authentication,
  );

  static const _suggestions = [
    "Generate text content",
    "Answer factual questions",
    "Translate text between languages",
    "Summarize lengthy documents",
    "Provide coding assistance",
    "Create schedules or plans",
    "Offer suggestions for creative projects",
    "Explain complex concepts simply",
    "Analyze data for patterns and trends",
    "Generate images or art",
    "Assist with debugging code",
    "Create interactive tutorials",
  ];

  final ConfigurationRepository configuration;
  final ChatsRepository chats;
  final CurrentChatRepository currentChat;
  final AuthenticationRepository authentication;

  String get userName => authentication().userName;
  Chat? get chat => currentChat();
  List<String> get suggestions => _suggestions;

  void onChatCancelled() => currentChat.update(null);
}

final homeControllerProvider = provider(
  (context) => HomeController(
    configurationRepositoryProvider(context),
    chatsRepositoryProvider(context),
    currentChatRepositoryProvider(context),
    authenticationRepositoryProvider(context),
  ),
);
