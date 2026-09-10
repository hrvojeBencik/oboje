import 'dart:async';

import 'package:injectable/injectable.dart';

/// A typed, app-wide broadcast bus. Any feature can [emit] an event and
/// any other feature can subscribe to just the type it cares about via
/// [on], without the two knowing about each other directly.
@lazySingleton
class AppEventBus {
  final StreamController<Object> _controller =
      StreamController<Object>.broadcast();

  /// Events of type [T] only, as they are [emit]ted.
  Stream<T> on<T>() =>
      _controller.stream.where((event) => event is T).cast<T>();

  /// Publishes [event] to every current and future subscriber of its type.
  void emit(Object event) => _controller.add(event);
}
