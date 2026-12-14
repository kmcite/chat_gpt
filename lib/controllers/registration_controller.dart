import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';
import 'package:flutter/material.dart';

class RegistrationController extends Controller {
  RegistrationController(this.authentication, this.router);

  final AuthenticationRepository authentication;
  final AppRouter router;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameText = Signal<String>('');
  final emailText = Signal<String>('');
  final passwordText = Signal<String>('');
  final obscurePassword = Signal<bool>(true);
  final authError = Signal<String>('');
  final busy = Signal<bool>(false);

  bool get canSubmit =>
      nameText.value.trim().isNotEmpty &&
      emailText.value.contains('@') &&
      passwordText.value.isNotEmpty;

  void onNameChanged(String value) {
    nameText.value = value;
    authError.value = '';
  }

  void onEmailChanged(String value) {
    emailText.value = value;
    authError.value = '';
  }

  void onPasswordChanged(String value) {
    passwordText.value = value;
    authError.value = '';
  }

  void toggleObscure() => obscurePassword.value = !obscurePassword.value;

  Future<void> onRegistered() async {
    busy.value = true;
    try {
      final ok = await authentication.register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );
      if (ok) {
        _showSnack('Account created — welcome!');
        // Registration also signs in — _RootPage swaps to HomeScreen and this
        // pushed page is popped back to the root.
        router.back();
      } else {
        authError.value = 'An account with this email already exists';
      }
    } catch (e, st) {
      debugPrint('register failed: $e\n$st');
      authError.value = 'Registration failed: ${e.toString().split('\n').first}';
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

  void onSignIn() => router.back();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

final registrationControllerProvider = provider(
  (context) => RegistrationController(
    authenticationRepositoryProvider(context),
    appRouterProvider(context),
  ),
);
