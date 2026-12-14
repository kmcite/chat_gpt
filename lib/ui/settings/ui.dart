import 'package:chat_gpt/controllers/settings_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(title: Padding(padding: EdgeInsets.all(8), child: Text('Account'))),
        ListTile(
          leading: const Icon(Icons.call_merge),
          title: Padding(padding: EdgeInsets.all(8), child: Text('EMAIL')),
        ),
        ListTile(
          leading: const Icon(Icons.emoji_events),
          title: Padding(padding: EdgeInsets.all(8), child: Text('SUBSCRIPTIONS')),
        ),
        ListTile(
          leading: const Icon(Icons.open_in_full),
          title: Padding(padding: EdgeInsets.all(8), child: Text('DATA CONTROLS')),
        ),
        ListTile(
          leading: const Icon(Icons.image),
          title: Padding(padding: EdgeInsets.all(8), child: Text('CUSTOM INSTRUCTIONS')),
        ),
      ],
    );
  }
}

class AppSection extends SignalConsumer {
  const AppSection({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = settingsControllerProvider(context);
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              settingsController.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            title: const Text('Dark mode'),
            trailing: Switch(
              value: settingsController.dark,
              onChanged: (_) => settingsController.onDarkToggled(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Version'),
            trailing: Text(settingsController.config.version),
          ),
        ],
      ),
    );
  }
}
