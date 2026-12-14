// Reactive primitives for state management:
//
// - [Signal] — mutable reactive value; reads inside a `SignalConsumer`
//   build or a [Computed] are tracked automatically.
// - [Computed] — derived value that recomputes when any signal it read
//   changes.

/// A minimal reactive signal: holds a value and synchronously notifies
/// listeners whenever [value] is set.
///
/// Unlike a broadcast stream this has no subscription lifecycle overhead —
/// listeners are plain callbacks. Repositories expose one [Signal] each and
/// widgets subscribe through `SignalConsumer`.
class Signal<T> {
  Signal(this._value);

  T _value;
  final _listeners = <void Function()>{};

  /// Set by `SignalConsumer` while its builder runs; receives every signal
  /// that is read, enabling automatic dependency tracking.
  static void Function(Signal<dynamic>)? readTracker;

  T get value {
    readTracker?.call(this);
    Computed._active?._track(this);
    return _value;
  }

  /// Invoke like a getter: `signal()` returns the current value.
  T call() => value;

  set value(T newValue) {
    _value = newValue;
    if (_listeners.isEmpty) return;
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  void clear() => _listeners.clear();
}

/// A lazily-evaluated derived value. Tracks every [Signal] read while
/// computing and recomputes — notifying its own listeners — when any of them
/// change. Reads inside a `SignalConsumer` build subscribe the widget to the
/// underlying signal, so the widget also rebuilds when the computed changes.
class Computed<T> {
  Computed(T Function() compute) : _compute = compute {
    _active = this;
    try {
      _signal = Signal<T>(compute());
    } finally {
      _active = null;
    }
  }

  final T Function() _compute;
  late final Signal<T> _signal;
  final _deps = <Signal<dynamic>>{};

  /// The computed currently running, if any — collects its signal reads.
  static Computed<dynamic>? _active;

  T get value => _signal.value;

  /// Invoke like a getter: `computed()` returns the current value.
  T call() => value;

  void _track(Signal<dynamic> dep) {
    if (_deps.add(dep)) dep.addListener(_refresh);
  }

  void _refresh() {
    for (final dep in _deps) {
      dep.removeListener(_refresh);
    }
    _deps.clear();
    final previous = _active;
    _active = this;
    try {
      _signal.value = _compute();
    } finally {
      _active = previous;
    }
  }
}

/// Constructor tear-off: `final fullName = computed(() => ...)`.
final computed = Computed.new;
