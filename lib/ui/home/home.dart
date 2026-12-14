import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/controllers/home_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/ui/history.dart';
import 'package:chat_gpt/ui/home/chat_interface.dart';
import 'package:chat_gpt/ui/home/message_input_bar.dart';
import 'package:chat_gpt/ui/home/suggestions_bar.dart';
import 'package:chat_gpt/ui/home/user_card.dart';
import 'package:chat_gpt/ui/settings/settings.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class HomeScreen extends SignalConsumer {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = homeControllerProvider(context);
    if (homeController.chat == null) {
      return Scaffold(
        drawer: const HistoryDrawer(),
        appBar: AppBar(
          title: const Text('Copilot'),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () =>
                  appRouterProvider(context).to(SettingsScreen()),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 16),
                const UserCard(),
                const Spacer(),
                const SuggestionsBar(),
                const MessageInputBar(),
              ],
            ),
          ),
        ),
      );
    } else {
      return const ChatInterface();
    }
  }
}
