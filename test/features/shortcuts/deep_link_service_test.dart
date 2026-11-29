import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:oboje_app/features/shortcuts/data/deep_link_service.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action_dispatcher.dart';

import 'shortcuts_fakes.dart';

class _FakeSource implements DeepLinkSource {
  _FakeSource([this.initial, this.delay = Duration.zero]);

  final Uri? initial;
  final Duration delay;
  final StreamController<Uri> controller = StreamController<Uri>.broadcast();

  @override
  Future<Uri?> initialLink() async {
    await Future<void>.delayed(delay);
    return initial;
  }

  @override
  Stream<Uri> get links => controller.stream;
}

Future<void> _pump() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  setUp(() {
    AppActionDispatcher.sessionTimeout = const Duration(milliseconds: 300);
  });

  DeepLinkService build(DispatcherHarness h, _FakeSource source) {
    final DeepLinkService service = DeepLinkService(source, h.dispatcher)
      ..start();
    addTearDown(service.dispose);
    addTearDown(h.session.close);
    addTearDown(source.controller.close);
    return service;
  }

  DispatcherHarness paired() => DispatcherHarness(
    session: SessionState.ready(testUser, testPartnership),
    lists: [list('a', 'Groceries'), list('b', 'Home')],
  );

  test('add-item link adds to the given list and shows the toast', () async {
    final DispatcherHarness h = paired();
    final _FakeSource source = _FakeSource();
    build(h, source);
    source.controller.add(Uri.parse('oboje://add-item?text=Milk&list=b'));
    await _pump();
    expect(h.added, ['b:Milk']);
    expect(h.ui.calls, ['toast:Milk:Home']);
  });

  test('add-item link without a list uses the last used list', () async {
    final DispatcherHarness h = paired();
    h.lastUsed.set('a');
    final _FakeSource source = _FakeSource();
    build(h, source);
    source.controller.add(Uri.parse('oboje://add-item?text=Oat%20milk'));
    await _pump();
    expect(h.added, ['a:Oat milk']);
    expect(h.ui.calls, ['toast:Oat milk:Groceries']);
  });

  test('add-item without text opens quick add', () async {
    final DispatcherHarness h = paired();
    final _FakeSource source = _FakeSource();
    build(h, source);
    source.controller.add(Uri.parse('oboje://add-item'));
    await _pump();
    expect(h.added, isEmpty);
    expect(h.ui.calls, ['addItemSheet']);
  });

  test('expense, event and shopping links', () async {
    final DispatcherHarness h = paired();
    final _FakeSource source = _FakeSource();
    build(h, source);
    source.controller
      ..add(Uri.parse('oboje://expense'))
      ..add(Uri.parse('oboje://event'))
      ..add(Uri.parse('oboje://shopping?list=b'));
    await _pump();
    expect(h.ui.calls, ['expenseSheet', 'eventSheet', 'shopping:b']);
  });

  test('the auth callback and unknown links are not touched', () async {
    final DispatcherHarness h = paired();
    final _FakeSource source = _FakeSource();
    build(h, source);
    source.controller
      ..add(Uri.parse('oboje://login-callback/?code=abc'))
      ..add(Uri.parse('oboje://login-callback/'))
      ..add(Uri.parse('https://example.com/add-item?text=x'))
      ..add(Uri.parse('oboje://whatever'));
    await _pump();
    expect(h.ui.calls, isEmpty);
    expect(h.added, isEmpty);
  });

  test('signed out: link ignored', () async {
    final DispatcherHarness h = DispatcherHarness(
      session: const SessionState.signedOut(),
      lists: [list('a', 'Groceries')],
    );
    final _FakeSource source = _FakeSource();
    build(h, source);
    source.controller.add(Uri.parse('oboje://add-item?text=Milk'));
    await _pump();
    expect(h.added, isEmpty);
    expect(h.ui.calls, isEmpty);
  });

  test(
    'cold start link waits for the session; a replay is not doubled',
    () async {
      final DispatcherHarness h = DispatcherHarness(
        lists: [list('a', 'Groceries')],
      );
      final Uri link = Uri.parse('oboje://add-item?text=Milk');
      final _FakeSource source = _FakeSource(link);
      build(h, source);
      await _pump();
      source.controller.add(link); // the platform replaying the launch link
      await _pump();
      expect(h.added, isEmpty);
      h.ready();
      await _pump();
      expect(h.added, ['a:Milk']);
    },
  );

  test('a replay is suppressed however long the session takes', () async {
    final DispatcherHarness h = DispatcherHarness(
      lists: [list('a', 'Groceries')],
    );
    AppActionDispatcher.sessionTimeout = const Duration(seconds: 5);
    final Uri link = Uri.parse('oboje://shopping?list=a');
    final _FakeSource source = _FakeSource(link);
    build(h, source);
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    source.controller.add(link);
    await _pump();
    h.ready();
    await _pump();
    expect(h.ui.calls, ['shopping:a']);
  });

  test('a replay that arrives before the launch link is read', () async {
    final DispatcherHarness h = paired();
    final Uri link = Uri.parse('oboje://shopping?list=a');
    final _FakeSource source = _FakeSource(
      link,
      const Duration(milliseconds: 50),
    );
    build(h, source);
    source.controller.add(link);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(h.ui.calls, ['shopping:a']);
  });

  test('the same link tapped again after launch is handled', () async {
    final DispatcherHarness h = paired();
    final Uri link = Uri.parse('oboje://shopping?list=a');
    final _FakeSource source = _FakeSource(link);
    build(h, source);
    await _pump();
    source.controller.add(link);
    await _pump();
    expect(h.ui.calls, ['shopping:a', 'shopping:a']);
  });
}
