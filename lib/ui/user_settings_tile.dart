import 'package:chat_gpt/controllers/settings_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class UserSettingsTile extends SignalConsumer {
  const UserSettingsTile({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = settingsControllerProvider(context);
    return ListTile(
      onTap: settingsController.openSettings,
      leading: const CircleAvatar(
        child: Icon(
          Icons.supervised_user_circle,
        ),
      ),
      title: Text(settingsController.userName),
      subtitle: Text('tap to open settings'),
      trailing: CircleAvatar(
        child: const Icon(Icons.settings),
      ),
    );
  }
}

