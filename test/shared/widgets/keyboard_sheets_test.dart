import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/lists/domain/list_templates.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/features/lists/presentation/bloc/lists_cubit.dart';
import 'package:oboje_app/features/lists/presentation/widgets/new_list_sheet.dart';
import 'package:oboje_app/features/lists/presentation/widgets/quick_add_item_sheet.dart';
import 'package:oboje_app/shared/widgets/app_bottom_sheet.dart';

const double _keyboard = 300;

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext) show,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => show(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // The keyboard rises.
    tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
    await tester.pumpAndSettle();
  }

  void expectAboveKeyboard(WidgetTester tester, Finder field) {
    final Rect rect = tester.getRect(field);
    expect(rect.bottom, lessThanOrEqualTo(800 - _keyboard));
    expect(rect.top, greaterThanOrEqualTo(0));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('quick-add list item field sits above the keyboard', (
    tester,
  ) async {
    await tester.runAsync(
      () => getIt<ListsRepository>().createList(
        name: 'Groceries',
        type: ListType.simple,
      ),
    );
    await open(tester, (c) => showQuickAddItemSheet(c));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    final Finder field = find.byType(EditableText);
    expect(field, findsOneWidget);
    expectAboveKeyboard(tester, field);
    await close(tester);
  });

  testWidgets('new list sheet field sits above the keyboard', (tester) async {
    final ListsCubit cubit = getIt<ListsCubit>();
    await open(tester, (c) => showNewListSheet(c, cubit: cubit));
    final Finder field = find.byType(EditableText).first;
    expectAboveKeyboard(tester, field);
    await close(tester);
    await cubit.close();
  });

  testWidgets('the new list sheet can open with a template picked', (
    tester,
  ) async {
    final ListsCubit cubit = getIt<ListsCubit>();
    await open(
      tester,
      (c) => showNewListSheet(
        c,
        cubit: cubit,
        initialTemplate: ListTemplate.tripPacking,
      ),
    );
    final EditableText name = tester.widget<EditableText>(
      find.byType(EditableText).first,
    );
    expect(name.controller.text, 'Trip packing');
    await close(tester);
    await cubit.close();
  });

  testWidgets('a tall sheet can scroll its last field above the keyboard', (
    tester,
  ) async {
    await open(
      tester,
      (c) => AppBottomSheet.show<void>(
        c,
        title: 'Tall',
        child: Column(
          children: [
            for (int i = 0; i < 12; i++)
              TextField(
                key: Key('f$i'),
                decoration: InputDecoration(hintText: '$i'),
              ),
          ],
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('f11')));
    await tester.pumpAndSettle();
    expectAboveKeyboard(tester, find.byKey(const Key('f11')));
    await close(tester);
  });

  testWidgets('a safe-area modal sheet (event/transaction style) clears it', (
    tester,
  ) async {
    await open(
      tester,
      (c) => showAppModalSheet<void>(
        c,
        useSafeArea: true,
        builder: (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [TextField(key: Key('only'))],
          ),
        ),
      ),
    );
    expectAboveKeyboard(tester, find.byKey(const Key('only')));
    await close(tester);
  });
}
