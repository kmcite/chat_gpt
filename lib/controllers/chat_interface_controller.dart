import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/domain/apis/chats_repository.dart';
import 'package:chat_gpt/domain/models/chat.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';
import 'package:flutter/material.dart';

/// Everything the chat screen needs: the active conversation, its messages,
/// and the composer (draft text, send, voice).
class ChatInterfaceController extends Controller {
  ChatInterfaceController(
    this.chats,
    this.currentChat,
    this.messages,
    this.authentication,
  );

  final ChatsRepository chats;
  final CurrentChatRepository currentChat;
  final MessagesRepository messages;
  final AuthenticationRepository authentication;

  final messageController = TextEditingController();
  final inputText = Signal<String>('');

  Chat? get chat => currentChat();

  Iterable<Message> getMessages(String chatId) {
    return messages().where((message) => message.chatId == chatId);
  }

  Iterable<Message> get messageList {
    final active = chat;
    return active == null ? const [] : getMessages(active.id);
  }

  void onChatCancelled() => currentChat.update(null);

  /// ACTIONS

  void onMessageSent() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;
    messageController.clear();
    inputText.value = '';

    final ownerId = authentication().user?.id;

    var activeChat = chat;
    if (activeChat == null) {
      // First message of a new chat — title it after the prompt.
      activeChat = Chat()
        ..title = _chatTitle(text)
        ..userId = ownerId;
      chats.put(activeChat);
      currentChat.update(activeChat);
    }

    messages.put(
      Message()
        ..message = text
        ..chatId = activeChat.id
        ..userId = ownerId
        ..role = 'user',
    );

    _simulateReply(activeChat.id, text, ownerId);
  }

  static String _chatTitle(String text) =>
      text.length <= 40 ? text : '${text.substring(0, 40)}…';

  /// No backend yet — emit a canned assistant reply so the chat feels alive.
  /// Replace with a real model call when one is wired up.
  void _simulateReply(String chatId, String prompt, String? ownerId) {
    Future.delayed(const Duration(milliseconds: 900), () {
      messages.put(
        Message()
          ..message = _cannedReply(prompt)
          ..chatId = chatId
          ..userId = ownerId
          ..role = 'ai',
      );
    });
  }

  static String _cannedReply(String prompt) {
    final p = prompt.toLowerCase();
    if (p.contains('hello') || p.contains('hi ') || p == 'hi') {
      return 'Hello! How can I help you today?';
    }
    if (p.contains('weather')) {
      return "I can't check live weather, but I can help you plan around it — "
          'what does your day look like?';
    }
    if (p.contains('code') || p.contains('debug') || p.contains('error')) {
      return 'Share the snippet or the error message and I\'ll take a look. '
          '(Simulated reply — connect a real model for actual help.)';
    }
    if (p.contains('translate')) {
      return 'Tell me the text and the target language — for example '
          '"translate hello to Urdu".';
    }
    return 'You said: "$prompt". This is a simulated response — '
        'wire up a real model to get actual answers.';
  }

  /// Sends a suggestion-chip prompt as if the user typed it — creates a new
  /// chat when none is active.
  void sendSuggestion(String text) {
    messageController.text = text;
    inputText.value = text;
    onMessageSent();
  }

  void onVoiceActivated() {
    print('voice');
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}

final chatInterfaceControllerProvider = provider(
  (context) => ChatInterfaceController(
    chatsRepositoryProvider(context),
    currentChatRepositoryProvider(context),
    messagesRepositoryProvider(context),
    authenticationRepositoryProvider(context),
  ),
);
