import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/l10n/locale_cubit.dart';
import 'package:twogether_app/core/plus/plus_access.dart';
import 'package:twogether_app/core/plus/store_entitlement.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/session/last_used_list.dart';
import 'package:twogether_app/core/testing/fake_locale_store.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/auth/domain/entities/auth_user.dart';
import 'package:twogether_app/features/calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_running_balance_use_case.dart';
import 'package:twogether_app/features/lists/domain/usecases/watch_items_use_case.dart';
import 'package:twogether_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_state.dart';
import 'package:twogether_app/features/widgets/data/home_widget_sync_service.dart';
import 'package:twogether_app/features/widgets/data/home_widget_writer.dart';
import 'package:twogether_app/features/widgets/domain/widget_snapshot.dart';

class _MockSession extends MockCubit<SessionState> implements SessionCubit {}

class _MockBalance extends Mock implements WatchRunningBalanceUseCase {}

class _MockUpcoming extends Mock implements WatchUpcomingEventsUseCase {}

class _MockLists extends Mock implements WatchListsUseCase {}

class _MockItems extends Mock implements WatchItemsUseCase {}

const MethodChannel _channel = MethodChannel('home_widget');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;
  late _MockSession session;
  late StreamController<SessionState> states;
  late AppDatabase db;
  late HomeWidgetSyncService service;

  setUp(() {
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
          calls.add(call);
          return true;
        });
    session = _MockSession();
    states = StreamController<SessionState>.broadcast();
    whenListen(
      session,
      states.stream,
      initialState: const SessionState.loading(),
    );
    db = AppDatabase.forTesting();
    service = HomeWidgetSyncService(
      session,
      HomeWidgetWriter(debounce: const Duration(milliseconds: 10)),
      _MockBalance(),
      _MockUpcoming(),
      _MockLists(),
      _MockItems(),
      LastUsedList(),
      CurrentPartnership(),
      db,
      LocaleCubit(FakeLocaleStore()),
      FixedClock(DateTime(2026, 11, 17, 10)),
      PlusAccess(
        CurrentPartnership(),
        FixedClock(DateTime(2026, 11, 17, 10)),
        StoreEntitlement(),
      ),
    );
  });

  tearDown(() async {
    await service.stop();
    await states.close();
    await db.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  List<MethodCall> saves() =>
      calls.where((MethodCall c) => c.method == 'saveWidgetData').toList();

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  test('loading leaves the widgets untouched', () async {
    service.start();
    await settle();
    expect(saves(), isEmpty);
  });

  test('sign-out clears the snapshot', () async {
    service.start();
    states.add(const SessionState.signedOut());
    await settle();

    expect(saves(), hasLength(1));
    expect(saves().single.arguments['id'], WidgetSnapshot.storageKey);
    expect(saves().single.arguments['data'], isNull);
    expect(
      calls.where((MethodCall c) => c.method == 'updateWidget'),
      hasLength(widgetTargets.length),
    );
  });

  test('losing the partnership writes the "not paired" snapshot', () async {
    service.start();
    states.add(
      const SessionState.needsPartner(AuthUser(id: 'u1', email: 'a@b.c'), null),
    );
    await settle();

    expect(saves(), hasLength(1));
    final Map<String, Object?> json = jsonDecode(
      saves().single.arguments['data'] as String,
    ) as Map<String, Object?>;
    expect(json['paired'], false);
    expect(json['balance'], isNull);
    expect(json.toString(), isNot(contains('a@b.c')));
  });
}
