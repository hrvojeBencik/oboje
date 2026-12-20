import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/testing/fake_scan_feedback_repository.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/scan/domain/scan_feedback.dart';
import 'package:oboje_app/features/scan/domain/scan_feedback_repository.dart';
import 'package:oboje_app/features/scan/domain/scan_fill.dart';
import 'package:oboje_app/features/scan/presentation/widgets/receipt_scan_banner.dart';
import 'package:oboje_app/features/scan/presentation/widgets/scan_feedback_prompt.dart';

void main() {
  late FakeScanFeedbackRepository repo;
  late List<AnalyticsRecord> records;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    repo = getIt<ScanFeedbackRepository>() as FakeScanFeedbackRepository;
    records = <AnalyticsRecord>[];
    Analytics.debugRecorder = records.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await getIt.reset();
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('hr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a thumb saves the rating with the scan kind and outcome', (
    tester,
  ) async {
    await pump(
      tester,
      const ScanFeedbackPrompt(kind: ScanKind.receipt, outcome: 'partial'),
    );

    expect(find.text('Je li skeniranje uspjelo?'), findsOneWidget);
    expect(find.byKey(const Key('scanFeedbackComment')), findsNothing);

    await tester.tap(find.byKey(const Key('scanFeedbackUp')));
    await tester.pumpAndSettle();

    expect(repo.rows, hasLength(1));
    final ScanFeedback row = repo.rows.values.single;
    expect(row.kind, ScanKind.receipt);
    expect(row.rating, ScanRating.up);
    expect(row.outcome, 'partial');
    expect(row.locale, 'hr');
    expect(row.comment, isNull);
    expect(find.text('Hvala na povratnoj informaciji!'), findsOneWidget);
    expect(find.byKey(const Key('scanFeedbackComment')), findsOneWidget);

    final AnalyticsRecord rated = records.singleWhere(
      (AnalyticsRecord r) => r.type == AnalyticsEvent.scanRated,
    );
    expect(rated.props, <String, Object?>{
      'kind': 'receipt',
      'rating': 'up',
      'outcome': 'partial',
    });
  });

  testWidgets('changing the thumb and adding a comment update the same row', (
    tester,
  ) async {
    await pump(
      tester,
      const ScanFeedbackPrompt(kind: ScanKind.list, outcome: 'found', items: 4),
    );

    await tester.tap(find.byKey(const Key('scanFeedbackUp')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scanFeedbackDown')));
    await tester.pumpAndSettle();

    expect(repo.rows, hasLength(1));
    expect(repo.rows.values.single.rating, ScanRating.down);

    await tester.tap(find.byKey(const Key('scanFeedbackComment')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('scanFeedbackCommentField')),
        matching: find.byType(EditableText),
      ),
      '  Rukopis, nije uhvatio nijednu reč  ',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('scanFeedbackSend')));
    await tester.pumpAndSettle();

    expect(repo.saves, 3);
    expect(repo.rows, hasLength(1));
    final ScanFeedback row = repo.rows.values.single;
    expect(row.kind, ScanKind.list);
    expect(row.rating, ScanRating.down);
    expect(row.items, 4);
    expect(row.comment, 'Rukopis, nije uhvatio nijednu reč');
    expect(find.text('Uredi komentar'), findsOneWidget);
  });

  testWidgets('a failed save stays quiet', (tester) async {
    repo.failWith = Exception('offline');
    await pump(tester, const ScanFeedbackPrompt(kind: ScanKind.receipt));

    await tester.tap(find.byKey(const Key('scanFeedbackDown')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(repo.saves, 1);
    expect(find.text('Hvala na povratnoj informaciji!'), findsOneWidget);
  });

  testWidgets('the receipt banner asks again after a new scan', (tester) async {
    Widget banner(int serial) => ReceiptScanBanner(
      fill: ScanFill(amount: true, date: true, serial: serial),
    );
    await pump(tester, banner(1));
    expect(find.byType(ScanFeedbackPrompt), findsOneWidget);

    await tester.tap(find.byKey(const Key('scanFeedbackUp')));
    await tester.pumpAndSettle();
    expect(repo.rows.values.single.outcome, 'found');

    await pump(tester, banner(2));
    expect(find.text('Je li skeniranje uspjelo?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('scanFeedbackDown')));
    await tester.pumpAndSettle();
    expect(repo.rows, hasLength(2));
  });

  testWidgets('no prompt before the first scan', (tester) async {
    await pump(tester, const ReceiptScanBanner(fill: null));
    expect(find.byType(ScanFeedbackPrompt), findsNothing);
  });
}
