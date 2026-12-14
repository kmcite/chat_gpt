import 'package:chat_gpt/controllers/chat_interface_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class MessageInputBar extends SignalConsumer {
  const MessageInputBar({super.key});

  @override
  Widget build(BuildContext context) {
    final chatController = chatInterfaceControllerProvider(context);
    final canSend = chatController.inputText.value.isNotEmpty;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: TextField(
          controller: chatController.messageController,
          textInputAction: TextInputAction.send,
          onChanged: (value) => chatController.inputText.value = value,
          onSubmitted: (_) {
            if (canSend) chatController.onMessageSent();
          },
          decoration: InputDecoration(
            hintText: 'Type a message',
            suffixIcon: IconButton(
              icon: Icon(canSend ? Icons.arrow_upward : Icons.mic),
              onPressed: canSend
                  ? chatController.onMessageSent
                  : chatController.onVoiceActivated,
            ),
          ),
        ),
      ),
    );
  }
}
