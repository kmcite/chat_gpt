import 'dart:async';

import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/domain/apis/chats_repository.dart';
import 'package:chat_gpt/domain/models/chat.dart';
import 'package:chat_gpt/utils/provider.dart';

class HistoryController extends Controller {
  HistoryController(
    this.chats,
    this.currentChat,
    this.messages,
    this.authentication,
  );

  final ChatsRepository chats;
  final CurrentChatRepository currentChat;
  final MessagesRepository messages;
  final AuthenticationRepository authentication;

  Chat? get selectedChat => currentChat();

  /// Only chats owned by the signed-in user. Chats with no owner predate
  /// accounts and stay visible to everyone.
  Iterable<Chat> get chatList {
    final uid = authentication().user?.id;
    return chats().where((c) => c.userId == null || c.userId == uid);
  }

  void selectChat(Chat chat) {
    // Guard against selecting a chat that was just deleted.
    if (!chatList.any((c) => c.id == chat.id)) return;
    currentChat.update(chat);
  }

  void startNewChat() => currentChat.update(null);

  /// Deletes a chat and everything that belongs to it. If the deleted chat
  /// is currently open, the active chat is cleared so the UI returns to the
  /// home view instead of showing a ghost conversation.
  void deleteChat(Chat chat) {
    for (final message
        in messages().where((m) => m.chatId == chat.id).toList()) {
      unawaited(messages.remove(message));
    }
    unawaited(chats.remove(chat));
    if (currentChat()?.id == chat.id) {
      currentChat.update(null);
    }
  }
}

final historyControllerProvider = provider(
  (context) => HistoryController(
    chatsRepositoryProvider(context),
    currentChatRepositoryProvider(context),
    messagesRepositoryProvider(context),
    authenticationRepositoryProvider(context),
  ),
);
