import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/ui/registration.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';
import 'package:flutter/material.dart';

class LoginController extends Controller {
  LoginController(this.authentication, this.router);

  final AuthenticationRepository authentication;
  final AppRouter router;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailText = Signal<String>('');
  final passwordText = Signal<String>('');
  final obscurePassword = Signal<bool>(true);
  final authError = Signal<String>('');
  final busy = Signal<bool>(false);

  bool get authenticated => authentication.authenticated;
  bool get canSubmit =>
      emailText.value.contains('@') && passwordText.value.isNotEmpty;

  void onEmailChanged(String value) {
    emailText.value = value;
    authError.value = '';
  }

  void onPasswordChanged(String value) {
    passwordText.value = value;
    authError.value = '';
  }

  void toggleObscure() => obscurePassword.value = !obscurePassword.value;

  Future<void> onLoggedIn() async {
    // _RootPage swaps LoginScreen -> HomeScreen automatically
    // when the authentication signal updates.
    busy.value = true;
    try {
      final ok = await authentication.login(
        emailController.text.trim(),
        passwordController.text,
      );
      if (ok) {
        _showSnack('Welcome back, ${authentication().userName}');
      } else {
        authError.value = 'Invalid email or password';
      }
    } catch (e, st) {
      debugPrint('login failed: $e\n$st');
      authError.value = 'Something went wrong: ${e.toString().split('\n').first}';
    } finally {
      busy.value = false;
    }
  }

  void _showSnack(String message) {
    final context = router.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void onRegister() => router.to(RegistrationScreen());

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

final loginControllerProvider = provider(
  (context) => LoginController(
    authenticationRepositoryProvider(context),
    appRouterProvider(context),
  ),
);
