import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/domain/apis/configuration_repository.dart';
import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/ui/settings/settings.dart';
import 'package:chat_gpt/utils/provider.dart';

/// Single controller for everything settings-related: the signed-in user,
/// voice/language preferences, navigation into settings, and logout.
class SettingsController extends Controller {
  SettingsController(
    this.authentication,
    this.configuration,
    this.router,
  );

  final AuthenticationRepository authentication;
  final ConfigurationRepository configuration;
  final AppRouter router;

  String get userName => authentication().userName;
  Configuration get config => configuration();
  bool get dark => configuration().dark;

  void onDarkToggled() => configuration.dark(!dark);

  void onVoiceOverChanged(VoiceOvers voiceOver) =>
      configuration.voiceOver(voiceOver);

  void onLanguageChanged(Languages language) =>
      configuration.language(language);

  void openSettings() => router.to(SettingsScreen());

  void logout() {
    authentication.logout();
    // _RootPage swaps the root to LoginScreen on the auth signal; reset just
    // clears pushed pages (settings, chat) instead of stacking another login.
    router.reset();
  }
}

final settingsControllerProvider = provider(
  (context) => SettingsController(
    authenticationRepositoryProvider(context),
    configurationRepositoryProvider(context),
    appRouterProvider(context),
  ),
);
