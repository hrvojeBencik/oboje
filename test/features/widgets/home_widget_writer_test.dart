import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/widgets/data/home_widget_writer.dart';
import 'package:twogether_app/features/widgets/domain/widget_snapshot.dart';

const MethodChannel _channel = MethodChannel('home_widget');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;

  setUp(() {
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
          calls.add(call);
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  List<MethodCall> saves() =>
      calls.where((MethodCall c) => c.method == 'saveWidgetData').toList();
  List<MethodCall> updates() =>
      calls.where((MethodCall c) => c.method == 'updateWidget').toList();

  test('debounces: a burst of changes writes only the last snapshot', () async {
    final HomeWidgetWriter writer = HomeWidgetWriter(
      debounce: const Duration(milliseconds: 30),
    );
    writer.schedule(() => '{"a":1}');
    writer.schedule(() => '{"a":2}');
    writer.schedule(() => '{"a":3}');
    expect(saves(), isEmpty);

    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(saves(), hasLength(1));
    final MethodCall save = saves().single;
    expect(save.arguments['id'], WidgetSnapshot.storageKey);
    expect(save.arguments['data'], '{"a":3}');
    // Both widgets are asked to redraw, once each.
    expect(updates(), hasLength(widgetTargets.length));
    expect(
      updates().map((MethodCall c) => c.arguments['ios']).toList(),
      widgetTargets.map((WidgetTarget t) => t.iosKind).toList(),
    );
    writer.dispose();
  });

  test('sets the App Group before the first write', () async {
    final HomeWidgetWriter writer = HomeWidgetWriter(
      debounce: const Duration(milliseconds: 10),
    );
    writer.schedule(() => '{}');
    await writer.flush();
    expect(calls.first.method, 'setAppGroupId');
    expect(calls.first.arguments['groupId'], widgetAppGroupId);
    writer.dispose();
  });

  test('flush writes now; an identical snapshot is skipped', () async {
    final HomeWidgetWriter writer = HomeWidgetWriter(
      debounce: const Duration(hours: 1),
    );
    writer.schedule(() => '{"same":true}');
    await writer.flush();
    expect(saves(), hasLength(1));

    writer.schedule(() => '{"same":true}');
    await writer.flush();
    expect(saves(), hasLength(1));

    writer.schedule(() => '{"same":false}');
    await writer.flush();
    expect(saves(), hasLength(2));
    writer.dispose();
  });

  test('clear removes the snapshot, redraws, drops a queued write', () async {
    final HomeWidgetWriter writer = HomeWidgetWriter(
      debounce: const Duration(milliseconds: 30),
    );
    writer.schedule(() => '{"secret":1}');
    await writer.clear();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final List<MethodCall> written = saves();
    expect(written, hasLength(1));
    expect(written.single.arguments['id'], WidgetSnapshot.storageKey);
    expect(written.single.arguments['data'], isNull);
    expect(updates(), hasLength(widgetTargets.length));
    writer.dispose();
  });

  test('a plugin failure never throws out of the writer', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
          throw PlatformException(code: 'boom');
        });
    final HomeWidgetWriter writer = HomeWidgetWriter(
      debounce: const Duration(milliseconds: 5),
    );
    writer.schedule(() => '{}');
    await writer.flush();
    await writer.clear();
    writer.dispose();
  });
}
