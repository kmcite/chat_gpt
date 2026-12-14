import 'package:flutter/material.dart';

import 'package:chat_gpt/domain/apis/authentication.dart';
import 'package:chat_gpt/ui/home/home.dart';
import 'package:chat_gpt/ui/login.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

/// A declarative, reactive router built on Flutter's `Router`/`RouterDelegate`.
///
/// - The root page is [_RootPage], which reacts to the authentication signal.
/// - Pushed pages live in [_stack]; every push/go/pop calls
///   [notifyListeners], so the `Navigator` rebuilds its page list
///   automatically — the stack *is* the state.
/// - Signal-driven widgets inside pages keep working unchanged because
///   `SignalConsumer` tracking is independent of routing.
class AppRouterDelegate extends RouterDelegate<RouteSettings>
    with ChangeNotifier {
  AppRouterDelegate(this.authentication);

  final AuthenticationRepository authentication;
  final navigatorKey = GlobalKey<NavigatorState>();
  final List<_RouteEntry> _stack = [];
  int _nextId = 0;

  bool get canPop => _stack.isNotEmpty;

  List<Page<dynamic>> get _pages => [
    MaterialPage(
      key: const ValueKey('root'),
      child: _RootPage(authentication),
    ),
    for (final entry in _stack)
      MaterialPage(key: ValueKey(entry.id), child: entry.page),
  ];

  /// Push [page] on top of the stack.
  void push(Widget page) {
    _stack.add(_RouteEntry(_nextId++, page));
    notifyListeners();
  }

  /// Clear the whole stack and push [page] — the declarative `go`.
  void go(Widget page) {
    _stack
      ..clear()
      ..add(_RouteEntry(_nextId++, page));
    notifyListeners();
  }

  /// Drop every pushed page without adding a new one — the root route
  /// becomes the only page.
  void reset() {
    _stack.clear();
    notifyListeners();
  }

  /// Pop the top page. Returns false when the stack is empty (system back,
  /// dialogs and sheets are handled by the Navigator itself).
  bool pop() {
    if (_stack.isEmpty) return false;
    _stack.removeLast();
    notifyListeners();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: _pages,
      onDidRemovePage: (page) {
        // System back / maybePop landed on a pushed page — keep the
        // declarative stack in sync.
        if (_stack.isNotEmpty) {
          _stack.removeLast();
          notifyListeners();
        }
      },
    );
  }

  @override
  Future<bool> popRoute() async => pop();

  @override
  Future<void> setNewRoutePath(RouteSettings configuration) async {}
}

class _RouteEntry {
  _RouteEntry(this.id, this.page);

  final int id;
  final Widget page;
}

class _RouteInformationParser extends RouteInformationParser<RouteSettings> {
  const _RouteInformationParser();

  @override
  Future<RouteSettings> parseRouteInformationWithDependencies(
    RouteInformation routeInformation,
    BuildContext context,
  ) async => const RouteSettings(name: '/');

  Future<void> setNewRoutePath(RouteSettings configuration) async {}
}

/// Root page picker — reads the authentication signal during [build], so it
/// rebuilds automatically on login/logout. Controllers only update the
/// repository; they never navigate manually for auth changes.
class _RootPage extends SignalConsumer {
  const _RootPage(this.authentication);

  final AuthenticationRepository authentication;

  @override
  Widget build(BuildContext context) {
    return authentication.authenticated
        ? const HomeScreen()
        : const LoginScreen();
  }
}

/// Imperative facade over [AppRouterDelegate] — `to`/`push`/`go`/
/// `back`/`reset`/`presentSheet`/`presentDialog`. Depends on the
/// [AuthenticationRepository] so the root page can react to auth state.
class AppRouter {
  AppRouter(this.authentication)
    : delegate = AppRouterDelegate(authentication),
      routeInformationParser = const _RouteInformationParser(),
      backButtonDispatcher = RootBackButtonDispatcher();

  final AuthenticationRepository authentication;
  final AppRouterDelegate delegate;
  final RouteInformationParser<RouteSettings> routeInformationParser;
  final BackButtonDispatcher backButtonDispatcher;

  GlobalKey<NavigatorState> get navigatorKey => delegate.navigatorKey;

  BuildContext get _context => delegate.navigatorKey.currentContext!;

  /// Push [page] on top of the current stack.
  void to(Widget page) => delegate.push(page);

  /// Alias for [to].
  void push(Widget page) => delegate.push(page);

  /// Clear the stack and show [page] — equivalent to the old
  /// `toAndRemoveUntil`.
  void go(Widget page) => delegate.go(page);

  /// Alias for [go].
  void toAndRemoveUntil(Widget page) => delegate.go(page);

  /// Pop every pushed page — the auth-driven root page is all that remains.
  void reset() => delegate.reset();

  /// Pop the top page; falls back to the Navigator for dialogs/sheets.
  void back() {
    if (!delegate.pop()) {
      delegate.navigatorKey.currentState?.maybePop();
    }
  }

  /// Present [child] as a modal bottom sheet.
  Future<T?> presentSheet<T>(
    Widget child, {
    bool isScrollControlled = false,
  }) {
    return showModalBottomSheet<T>(
      context: _context,
      isScrollControlled: isScrollControlled,
      builder: (_) => child,
    );
  }

  /// Present [child] as a dialog.
  Future<T?> presentDialog<T>(Widget child) {
    return showDialog<T>(context: _context, builder: (_) => child);
  }
}

/// Resolve with `appRouterProvider(context)` — the single [AppRouter]
/// instance shared by the router and all callers.
final appRouterProvider = provider(
  (context) => AppRouter(
    authenticationRepositoryProvider(context),
  ),
);
