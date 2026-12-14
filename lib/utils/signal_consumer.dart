import 'package:chat_gpt/utils/reactive.dart';
import 'package:flutter/material.dart';

/// A widget that rebuilds itself whenever any [Signal] read inside its
/// [build] method changes.
///
/// Extend it like a `StatelessWidget` — implement [build] and access
/// providers through the context (`homeController(context)`), which resolves
/// them lazily from the `ProviderContainer`.
///
/// Every `signal.value`, `repo()` or `repo.value` read during [build] is
/// tracked automatically and becomes a rebuild dependency — the same
/// reactive-scope model used by signals/computed state management.
///
/// ```dart
/// class ChatCount extends SignalConsumer {
///   const ChatCount({super.key});
///
///   @override
///   Widget build(BuildContext context) {
///     final chatCount = chatCountControllerProvider(context);
///     return Text('${chatCount.chats().length} chats');
///   }
/// }
/// ```
abstract class SignalConsumer extends StatefulWidget {
  const SignalConsumer({super.key});

  /// Builds this widget. Any signal read here becomes a rebuild dependency.
  Widget build(BuildContext context);

  @override
  State<SignalConsumer> createState() => _SignalConsumerState();
}

class _SignalConsumerState extends State<SignalConsumer> {
  /// Signals this widget is currently subscribed to.
  final _subscriptions = <Signal<dynamic>, void Function()>{};
  bool _building = false;

  void _onSignal() {
    if (!mounted) return;
    if (_building) {
      // A signal was set while this widget was building — the current build
      // may have read a stale value, so schedule one more rebuild.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final previous = Signal.readTracker;
    final tracked = <Signal<dynamic>>{};
    Signal.readTracker = tracked.add;
    _building = true;

    final Widget child;
    try {
      child = widget.build(context);
    } finally {
      _building = false;
      Signal.readTracker = previous;
    }

    // Unsubscribe signals no longer read, subscribe newly read ones.
    _subscriptions.removeWhere((signal, listener) {
      if (tracked.contains(signal)) return false;
      signal.removeListener(listener);
      return true;
    });
    for (final signal in tracked) {
      if (_subscriptions.containsKey(signal)) continue;
      _subscriptions[signal] = _onSignal;
      signal.addListener(_onSignal);
    }
    return child;
  }

  @override
  void dispose() {
    for (final entry in _subscriptions.entries) {
      entry.key.removeListener(entry.value);
    }
    _subscriptions.clear();
    super.dispose();
  }
}
