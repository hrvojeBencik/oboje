import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/features/attachments/domain/entities/attachment.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/receipts/domain/entities/receipt_entry.dart';
import 'package:oboje_app/features/receipts/presentation/widgets/receipt_viewer_launcher.dart';

void main() {
  final ReceiptEntry entry = ReceiptEntry(
    attachment: const Attachment(
      id: 'a1',
      parentType: AttachmentParent.transaction,
      parentId: 't1',
      width: 10,
      height: 10,
      position: 0,
    ),
    transaction: Transaction(
      id: 't1',
      amount: 100,
      type: TransactionType.expense,
      paidBy: Payer.user1,
      occurredOn: DateTime(2026, 12, 1),
      createdBy: 'u1',
      updatedAt: DateTime(2026, 12, 1),
    ),
  );

  for (final bool throws in <bool>[false, true]) {
    testWidgets('photo that cannot load ${throws ? 'throws' : 'is null'}: '
        'message, no photo_opened, returns false', (WidgetTester tester) async {
      final List<AnalyticsRecord> events = <AnalyticsRecord>[];
      Analytics.debugRecorder = events.add;
      addTearDown(() => Analytics.debugRecorder = null);
      bool? result;
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (BuildContext c) {
                ctx = c;
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      final Future<void> run = openReceiptViewer(
        ctx,
        entry: entry,
        currency: 'EUR',
        fileFor: (_) async => throws ? throw Exception('offline') : null,
      ).then((bool v) => result = v);
      await tester.pump();
      await run;
      await tester.pump();

      expect(result, isFalse);
      expect(
        find.text(AppLocalizations.of(ctx).receiptPhotoLoadFailed),
        findsOneWidget,
      );
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsPhotoOpened),
        isEmpty,
      );
    });
  }
}
