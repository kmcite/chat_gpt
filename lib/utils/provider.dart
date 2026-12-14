import 'package:flutter/widgets.dart';

import 'package:chat_gpt/utils/reactive.dart';

/// Lazy dependency-injection providers, Riverpod-style.
///
/// A [provider] is a callable object that acts as its own key: calling it
/// with a [BuildContext] resolves the instance from [ProviderContainer],
/// creating it on first use and caching it afterwards. The creation callback
/// receives the caller's [BuildContext], so providers can be resolved inside
/// the widget tree — and only where a context is available.
///
/// Note: the context is only passed at creation time and the instance is
/// cached globally — use it for lookups during creation, don't retain it.
///
/// ```dart
/// final chatsRepository = provider((_) => ChatsRepository());
/// final homeController = provider(
///   (context) => HomeController(
///     configurationRepository(context),
///     chatsRepository(context),
///   ),
/// );
///
/// // inside a widget:
/// final homeController = homeControllerProvider(context);
/// ```

final provider = Provider.new;

class Provider<T> {
  Provider(this.create);

  final T Function(BuildContext context) create;

  T call(BuildContext context) => ProviderContainer.get(this, context);
}

class ProviderContainer {
  ProviderContainer._();

  static final _instances = <Provider, Object?>{};

  static T get<T>(Provider<T> provider, BuildContext context) {
    final cached = _instances[provider];
    if (cached != null) return cached as T;
    final instance = provider.create(context);
    _instances[provider] = instance;
    return instance;
  }

  /// Clears all cached instances, calling [Controller.dispose] on any
  /// controller instances first. Mainly useful for tests.
  static void reset() {
    for (final instance in _instances.values) {
      if (instance is Controller) instance.dispose();
    }
    _instances.clear();
  }
}

/// Base class for screen/view controllers. Holds repositories (injected via
/// constructor) and reactive state ([Signal]s). Override [dispose] to clean
/// up resources like [TextEditingController]s.
abstract class Controller {
  const Controller();

  void dispose() {}
}
