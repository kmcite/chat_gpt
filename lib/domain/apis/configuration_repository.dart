import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';

class Configuration {
  var dark = (true);
  var version = ('0.1');
  var userName = ('Adnan Farooq');
  var voiceOver = VoiceOvers.breeze;
  var language = Languages.english;
}

enum VoiceOvers { juniper, cove, sky, ember, breeze, elen }

enum Languages { english, urdu, arabic, pashto }

class ConfigurationRepository {
  final signal = Signal<Configuration>(Configuration());

  Configuration get value => signal.value;
  Configuration call() => value;
  void update(Configuration config) => signal.value = config;

  void dark(bool dark) {
    update(value..dark = dark);
  }

  void version(String version) {
    update(value..version = version);
  }

  void userName(String userName) {
    update(value..userName = userName);
  }

  void voiceOver(VoiceOvers voiceOver) {
    update(value..voiceOver = voiceOver);
  }

  void language(Languages language) {
    update(value..language = language);
  }
}

final configurationRepositoryProvider = provider(
  (_) => ConfigurationRepository(),
);
