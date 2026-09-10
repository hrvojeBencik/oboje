/// Abstraction over [DateTime.now] so time can be faked in tests.
abstract class Clock {
  DateTime now();
}

/// Production [Clock] backed by the system clock.
class SystemClock implements Clock {
  @override
  DateTime now() => DateTime.now();
}

/// Test [Clock] that always returns a fixed instant.
class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}
