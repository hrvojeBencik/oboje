import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/events/app_event_bus.dart';

class Foo {
  const Foo(this.value);
  final String value;
}

class Bar {
  const Bar(this.value);
  final int value;
}

void main() {
  late AppEventBus bus;

  setUp(() {
    bus = AppEventBus();
  });

  group('AppEventBus', () {
    test('on<T> receives only events of that type', () async {
      final received = <Foo>[];
      final sub = bus.on<Foo>().listen(received.add);

      bus.emit(const Foo('a'));
      bus.emit(const Bar(1));
      bus.emit(const Foo('b'));

      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(received.map((e) => e.value).toList(), ['a', 'b']);
    });

    test('multiple subscribers each get their own type only', () async {
      final foos = <Foo>[];
      final bars = <Bar>[];
      final fooSub = bus.on<Foo>().listen(foos.add);
      final barSub = bus.on<Bar>().listen(bars.add);

      bus.emit(const Foo('x'));
      bus.emit(const Bar(42));

      await Future<void>.delayed(Duration.zero);
      await fooSub.cancel();
      await barSub.cancel();

      expect(foos.map((e) => e.value).toList(), ['x']);
      expect(bars.map((e) => e.value).toList(), [42]);
    });
  });
}
