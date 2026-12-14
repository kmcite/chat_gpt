import 'package:chat_gpt/controllers/chat_interface_controller.dart';
import 'package:chat_gpt/domain/models/chat.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/ui/history.dart';
import 'package:chat_gpt/ui/home/message_input_bar.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';
import 'package:flutter/widgets.dart' show State;

class ChatInterface extends SignalConsumer {
  const ChatInterface({super.key});

  @override
  Widget build(BuildContext context) {
    final chatInterfaceController = chatInterfaceControllerProvider(context);
    final chat = chatInterfaceController.chat;
    final theme = Theme.of(context);
    final messages = chatInterfaceController.messageList.toList();

    return Scaffold(
      drawer: const HistoryDrawer(),
      appBar: AppBar(
        title: Text(
          chat != null && chat.title.isNotEmpty ? chat.title : 'New chat',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: chatInterfaceController.onChatCancelled,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            size: 40,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.35,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No messages yet',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Say hello to start the conversation',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : _MessageList(messages: messages),
          ),
          const MessageInputBar(),
        ],
      ),
    );
  }
}

/// Scrollable message list with chat bubbles. Owns its [ScrollController]
/// and animates to the newest message whenever the list grows.
class _MessageList extends StatefulWidget {
  const _MessageList({required this.messages});

  final List<Message> messages;

  @override
  State<_MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<_MessageList> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollToEnd();
  }

  @override
  void didUpdateWidget(_MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messages.length != widget.messages.length) {
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: widget.messages.length,
      itemBuilder: (context, index) {
        final message = widget.messages[index];
        final isUser = message.role == 'user';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Align(
            alignment: isUser
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isUser
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  message.message,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
