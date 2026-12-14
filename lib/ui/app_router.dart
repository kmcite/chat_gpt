import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/ui/home/home.dart';
import 'package:chat_gpt/ui/login.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';
import 'package:flutter/material.dart';

/// Declarative root router.
///
/// Picks the home page from authentication state. Because it reads the
/// authentication signal during [build], it rebuilds automatically whenever
/// login/logout happens — controllers only need to update the repository,
/// never navigate manually.
class AppRouter extends SignalConsumer {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return authenticationRepositoryProvider(context).authenticated
        ? const HomeScreen()
        : const LoginScreen();
  }
}
