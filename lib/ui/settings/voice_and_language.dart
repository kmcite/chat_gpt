import 'package:chat_gpt/controllers/settings_controller.dart';
import 'package:chat_gpt/domain/apis/configuration_repository.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class VoiceAndLanguageView extends SignalConsumer {
  const VoiceAndLanguageView({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = settingsControllerProvider(context);
    final config = settingsController.config;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GroupLabel('Voice Over'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final voice in VoiceOvers.values)
                  ChoiceChip(
                    label: Text(_capitalize(voice.name)),
                    selected: voice == config.voiceOver,
                    showCheckmark: false,
                    onSelected: (_) =>
                        settingsController.onVoiceOverChanged(voice),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _GroupLabel('Language'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final language in Languages.values)
                  ChoiceChip(
                    label: Text(_capitalize(language.name)),
                    selected: language == config.language,
                    showCheckmark: false,
                    onSelected: (_) =>
                        settingsController.onLanguageChanged(language),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(
          alpha: 0.6,
        ),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
