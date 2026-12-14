import 'package:chat_gpt/controllers/registration_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class RegistrationScreen extends SignalConsumer {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final registrationController = registrationControllerProvider(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo mark
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.auto_awesome,
                      size: 32,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Join Copilot',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create an account to get started',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Form
                  Column(
                    children: [
                      TextField(
                        controller: registrationController.nameController,
                        textCapitalization: TextCapitalization.words,
                        onChanged: registrationController.onNameChanged,
                        decoration: const InputDecoration(
                          hintText: 'Full name',
                          labelText: 'Name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: registrationController.emailController,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: registrationController.onEmailChanged,
                        decoration: const InputDecoration(
                          hintText: 'Email',
                          labelText: 'Email',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: registrationController.passwordController,
                        obscureText:
                            registrationController.obscurePassword.value,
                        onChanged: registrationController.onPasswordChanged,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(
                              registrationController
                                      .obscurePassword
                                      .value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            onPressed:
                                registrationController.toggleObscure,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed:
                              registrationController.canSubmit &&
                                  !registrationController.busy.value
                              ? registrationController.onRegistered
                              : null,
                          child: registrationController.busy.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Create account'),
                        ),
                      ),
                      if (registrationController
                          .authError
                          .value
                          .isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            registrationController.authError.value,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Sign in link
                  TextButton.icon(
                    onPressed: registrationController.onSignIn,
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Already have an account? Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
