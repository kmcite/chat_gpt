import 'package:chat_gpt/controllers/chat_interface_controller.dart';
import 'package:chat_gpt/controllers/home_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class SuggestionsBar extends SignalConsumer {
  const SuggestionsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = homeControllerProvider(context);
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final suggestion in homeController.suggestions)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ActionChip(
                label: Text(suggestion),
                onPressed: () => chatInterfaceControllerProvider(context)
                    .sendSuggestion(suggestion),
              ),
            ),
        ],
      ),
    );
  }
}
