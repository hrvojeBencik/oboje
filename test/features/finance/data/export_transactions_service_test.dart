import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale, Rect;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/share/file_sharer.dart';
import 'package:oboje_app/core/testing/fake_export_directory.dart';
import 'package:oboje_app/core/testing/fake_file_sharer.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/export_transactions_service.dart';
import 'package:oboje_app/features/finance/domain/csv_exporter.dart';

class _ThrowingSharer extends FakeFileSharer {
  @override
  Future<FileShareOutcome> shareFile(
    String path, {
    String? mimeType,
    String? subject,
    Rect? origin,
  }) async => throw StateError('share sheet crashed');
}

CsvExportLabels _labels([String language = 'en']) {
  final AppLocalizations l10n = lookupAppLocalizations(Locale(language));
  return CsvExportLabels(
    colDate: l10n.csvColDate,
    colType: l10n.csvColType,
    colCategory: l10n.csvColCategory,
    colNote: l10n.csvColNote,
    colAmount: l10n.csvColAmount,
    colCurrency: l10n.csvColCurrency,
    colPaidBy: l10n.csvColPaidBy,
    colFund: l10n.csvColFund,
    colReceipt: l10n.csvColReceipt,
    colWarrantyUntil: l10n.csvColWarrantyUntil,
    typeExpense: l10n.csvTypeExpense,
    typeIncome: l10n.csvTypeIncome,
    typeFundDeposit: l10n.csvTypeFundDeposit,
    typeFundWithdrawal: l10n.csvTypeFundWithdrawal,
    payerShared: l10n.payerShared,
    payerMe: l10n.payerMe,
    payerPartnerFallback: l10n.formerPartner,
    yes: l10n.csvYes,
    no: l10n.csvNo,
  );
}

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late FakeFileSharer sharer;
  late FakeExportDirectory exportDir;
  late List<({String type, Map<String, Object?>? props, num? value})> events;
  final DateTime stamp = DateTime.utc(2026, 6, 15);

  ExportTransactionsService serviceAt(DateTime today, [FileSharer? s]) =>
      ExportTransactionsService(
        db,
        current,
        s ?? sharer,
        exportDir,
        FixedClock(today),
      );

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    sharer = FakeFileSharer();
    exportDir = FakeExportDirectory();
    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    final Directory dir = await exportDir.dir();
    if (await dir.exists()) await dir.delete(recursive: true);
    await db.close();
  });

  Future<void> insertTx(
    String id,
    DateTime on, {
    int amount = 1000,
    TransactionType type = TransactionType.expense,
    String? categoryId = 'c1',
    String? fundId,
    Payer paidBy = Payer.user1,
    String? note,
    DateTime? warrantyUntil,
    DateTime? deletedAt,
    String partnershipId = 'p1',
  }) => db.financeDao.upsertTransaction(
    TransactionsCompanion.insert(
      id: id,
      partnershipId: partnershipId,
      createdBy: 'u1',
      createdAt: stamp,
      updatedAt: stamp,
      deletedAt: Value(deletedAt),
      amount: amount,
      type: type,
      categoryId: Value(categoryId),
      fundId: Value(fundId),
      paidBy: paidBy,
      occurredOn: on,
      note: Value(note),
      warrantyUntil: Value(warrantyUntil),
    ),
  );

  Future<void> insertCategory(
    String id,
    String name, {
    String icon = 'cart',
    CategoryKind kind = CategoryKind.expense,
  }) => db.financeDao.upsertCategory(
    CategoriesCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: stamp,
      updatedAt: stamp,
      name: name,
      icon: icon,
      color: '#4A6B5D',
      kind: kind,
    ),
  );

  Future<void> insertProfile(String id, String name) =>
      db.partnershipDao.upsertProfile(
        ProfilesCompanion(
          userId: Value<String>(id),
          displayName: Value<String>(name),
          updatedAt: Value<DateTime>(stamp),
        ),
      );

  Future<String> readShared([int index = 0]) async {
    final List<int> bytes = await File(sharer.shared[index].path).readAsBytes();
    // `utf8.decode` drops the BOM; the BOM bytes are asserted separately.
    return utf8.decode(bytes);
  }

  List<String> finishedProps(String key) => <String>[
    for (final e in events)
      if (e.type == AnalyticsEvent.exportFinished) e.props![key]! as String,
  ];

  group('what each range exports', () {
    Future<void> seedAroundBoundaries() async {
      await insertCategory('c1', 'Groceries');
      for (final (String id, DateTime on) in <(String, DateTime)>[
        ('dec31', DateTime(2025, 12, 31)),
        ('jan01', DateTime(2026, 1, 1)),
        ('mar31', DateTime(2026, 3, 31)),
        ('apr01', DateTime(2026, 4, 1)),
        ('may31', DateTime(2026, 5, 31)),
        ('jun01', DateTime(2026, 6, 1)),
        ('jun15', DateTime(2026, 6, 15)),
        ('jun30', DateTime(2026, 6, 30)),
        ('jul01', DateTime(2026, 7, 1)),
        ('dec31b', DateTime(2026, 12, 31)),
        ('jan01n', DateTime(2027, 1, 1)),
      ]) {
        await insertTx(id, on, note: id);
      }
    }

    Future<List<String>> exportedNotes(ExportRange range) async {
      sharer.shared.clear();
      await serviceAt(DateTime(2026, 6, 15, 14, 30))
          .export(range: range, labels: _labels());
      final String csv = await readShared();
      return <String>[
        for (final String line in csv.split('\r\n').skip(1))
          if (line.isNotEmpty) line.split(',')[3],
      ];
    }

    test('month: from the 1st to the last day, nothing outside', () async {
      await seedAroundBoundaries();
      expect(await exportedNotes(ExportRange.month), <String>[
        'jun01',
        'jun15',
        'jun30',
      ]);
    });

    test('3 months: April 1st up to the end of June', () async {
      await seedAroundBoundaries();
      expect(await exportedNotes(ExportRange.quarter), <String>[
        'apr01',
        'may31',
        'jun01',
        'jun15',
        'jun30',
      ]);
    });

    test('year: January 1st to December 31st of this year', () async {
      await seedAroundBoundaries();
      final List<String> notes = await exportedNotes(ExportRange.year);
      expect(notes.first, 'jan01');
      expect(notes.last, 'dec31b');
      expect(notes, isNot(contains('dec31')));
      expect(notes, isNot(contains('jan01n')));
      expect(notes, hasLength(9));
    });

    test('everything: all rows, file named after the first and last', () async {
      await seedAroundBoundaries();
      final List<String> notes = await exportedNotes(ExportRange.all);
      expect(notes, hasLength(11));
      expect(
        sharer.shared.single.path.split('/').last,
        'oboje-expenses-2025-12-31-2027-01-01.csv',
      );
    });

    test(
      'an empty range still writes a header-only file and shares it',
      () async {
        await insertCategory('c1', 'Groceries');
        final FileShareOutcome outcome = await serviceAt(DateTime(2026, 6, 15))
            .export(range: ExportRange.month, labels: _labels());
        expect(outcome, FileShareOutcome.shared);
        final String csv = await readShared();
        expect(
          csv.split('\r\n').where((String l) => l.isNotEmpty),
          hasLength(1),
        );
        expect(finishedProps('rows'), <String>['0']);
      },
    );

    test(
      'a later month rolls the month and quarter windows correctly',
      () async {
        await insertCategory('c1', 'Groceries');
        await insertTx('nov', DateTime(2025, 11, 1), note: 'nov');
        await insertTx('oct', DateTime(2025, 10, 31), note: 'oct');
        await insertTx('dec', DateTime(2025, 12, 31), note: 'dec');
        await insertTx('feb', DateTime(2026, 2, 1), note: 'feb');
        await insertTx('mar', DateTime(2026, 3, 1), note: 'mar');
        sharer.shared.clear();
        await serviceAt(DateTime(2026, 1, 31))
            .export(range: ExportRange.quarter, labels: _labels());
        final String csv = await readShared();
        expect(csv, contains(',nov,'));
        expect(csv, contains(',dec,'));
        expect(csv, isNot(contains(',feb,')));
        expect(csv, isNot(contains(',oct,')));
        expect(csv, isNot(contains(',mar,')));
      },
    );
  });

  group('what is in the file', () {
    test('settlements, system category, deleted and other partnership rows '
        'are left out; income and fund moves are kept', () async {
      await insertCategory('c1', 'Groceries');
      await insertCategory(
        'c2',
        'Salary',
        icon: 'wallet2',
        kind: CategoryKind.income,
      );
      await insertCategory('sys', 'Settle up', icon: 'wallet');
      await db.financeDao.upsertFund(
        FundsCompanion.insert(
          id: 'f1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: stamp,
          updatedAt: stamp,
          name: 'Holiday',
          icon: 'plane',
        ),
      );
      final DateTime day = DateTime(2026, 6, 10);
      await insertTx('exp', day, note: 'Milk', amount: 450);
      await insertTx(
        'inc',
        day,
        type: TransactionType.income,
        categoryId: 'c2',
        amount: 300000,
        note: 'Pay',
      );
      await insertTx(
        'dep',
        day,
        type: TransactionType.fundDeposit,
        categoryId: null,
        fundId: 'f1',
        paidBy: Payer.shared,
        amount: 5000,
      );
      await insertTx('set', day, type: TransactionType.settlement, note: 'S');
      await insertTx('sys', day, categoryId: 'sys', note: 'SYS');
      await insertTx('del', day, deletedAt: stamp, note: 'DEL');
      await insertTx('oth', day, partnershipId: 'p2', note: 'OTH');

      await serviceAt(DateTime(2026, 6, 15))
          .export(range: ExportRange.month, labels: _labels());
      final String csv = await readShared();
      final List<String> lines = csv
          .split('\r\n')
          .where((String l) => l.isNotEmpty)
          .toList();
      expect(lines, hasLength(4));
      expect(csv, contains('2026-06-10,Expense,Groceries,Milk,4.50,EUR,'));
      expect(csv, contains('Income,Salary,Pay,3000.00,EUR'));
      expect(csv, contains('Fund deposit,,,50.00,EUR,Shared,Holiday,No,'));
      for (final String leaked in <String>['S,', 'SYS', 'DEL', 'OTH']) {
        expect(csv.contains(',$leaked'), isFalse, reason: leaked);
      }
      expect(finishedProps('rows'), <String>['1-10']);
    });

    test('names come from the two profiles, receipts and warranty are set, '
        'JPY has no decimals', () async {
      current.set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'JPY',
        user1Id: 'u1',
      );
      await insertProfile('u1', 'Hrvoje Bencik');
      await insertProfile('u2', 'Ana Anić');
      await insertCategory('c1', 'Groceries');
      final DateTime day = DateTime(2026, 6, 10);
      await insertTx(
        'a',
        day,
        amount: 1200,
        paidBy: Payer.user1,
        warrantyUntil: DateTime(2028, 6, 10),
      );
      await insertTx('b', day, amount: 800, paidBy: Payer.user2);
      await db.attachmentsDao.insertLocal(
        AttachmentsCompanion.insert(
          id: 'att1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: stamp,
          updatedAt: stamp,
          parentType: AttachmentParent.transaction,
          parentId: 'a',
          width: 10,
          height: 10,
          position: 0,
        ),
      );

      await serviceAt(DateTime(2026, 6, 15))
          .export(range: ExportRange.month, labels: _labels());
      final List<String> lines = (await readShared()).split('\r\n');
      expect(
        lines[1],
        '2026-06-10,Expense,Groceries,,1200,JPY,Hrvoje,,Yes,2028-06-10',
      );
      expect(lines[2], '2026-06-10,Expense,Groceries,,800,JPY,Ana,,No,');
    });

    test(
      'KWD keeps three decimals; the header follows the given language',
      () async {
        current.set(
          partnershipId: 'p1',
          userId: 'u1',
          partnerId: 'u2',
          currency: 'KWD',
          user1Id: 'u1',
        );
        await insertCategory('c1', 'Groceries');
        await insertTx('a', DateTime(2026, 6, 10), amount: 12345);
        await serviceAt(DateTime(2026, 6, 15))
            .export(range: ExportRange.month, labels: _labels('hr'));
        final String csv = await readShared();
        expect(csv, startsWith('Datum,Vrsta,'));
        expect(csv, contains(',12.345,KWD,'));
      },
    );

    test('the file is UTF-8 with BOM and the share carries mime, subject '
        'and origin', () async {
      await insertCategory('c1', 'Groceries');
      await insertTx('a', DateTime(2026, 6, 10), note: 'Čaj š đ ž');
      const Rect origin = Rect.fromLTWH(1, 2, 3, 4);
      await serviceAt(DateTime(2026, 6, 15)).export(
        range: ExportRange.month,
        labels: _labels(),
        shareOrigin: origin,
      );
      final SharedFileRecord record = sharer.shared.single;
      final List<int> bytes = await File(record.path).readAsBytes();
      expect(bytes.take(3), <int>[0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(bytes), contains('Čaj š đ ž'));
      expect(record.mimeType, 'text/csv');
      expect(record.subject, 'oboje-expenses-2026-06-01-2026-06-15.csv');
      expect(record.origin, origin);
      expect(
        record.path,
        '${(await exportDir.dir()).path}/oboje-expenses-2026-06-01-2026-06-15.csv',
      );
    });
  });

  group('files in the exports directory', () {
    test('the new file is kept after sharing; earlier csv files are removed '
        'on the next export, other files stay', () async {
      await insertCategory('c1', 'Groceries');
      await insertTx('a', DateTime(2026, 6, 10));
      final Directory dir = await exportDir.dir();
      await dir.create(recursive: true);
      final File stale = File('${dir.path}/oboje-expenses-old.csv')
        ..writeAsStringSync('old');
      final File other = File('${dir.path}/keep.txt')..writeAsStringSync('x');

      await serviceAt(DateTime(2026, 6, 15))
          .export(range: ExportRange.month, labels: _labels());
      final File first = File(sharer.shared.single.path);
      expect(first.existsSync(), isTrue);
      expect(stale.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);

      await serviceAt(DateTime(2026, 6, 15))
          .export(range: ExportRange.year, labels: _labels());
      final File second = File(sharer.shared.last.path);
      expect(second.existsSync(), isTrue);
      expect(first.existsSync(), isFalse);
      expect(
        dir.listSync().whereType<File>().where(
          (File f) => f.path.endsWith('.csv'),
        ),
        hasLength(1),
      );
    });

    test(
      'pruneTempExports is a no-op when the directory does not exist',
      () async {
        final Directory dir = await exportDir.dir();
        if (dir.existsSync()) dir.deleteSync(recursive: true);
        await serviceAt(DateTime(2026, 6, 15)).pruneTempExports();
        expect(dir.existsSync(), isFalse);
      },
    );

    test('exporting the same range twice overwrites one file', () async {
      await insertCategory('c1', 'Groceries');
      await insertTx('a', DateTime(2026, 6, 10));
      final ExportTransactionsService service = serviceAt(
        DateTime(2026, 6, 15),
      );
      await service.export(range: ExportRange.month, labels: _labels());
      await service.export(range: ExportRange.month, labels: _labels());
      expect(sharer.shared[0].path, sharer.shared[1].path);
      expect(File(sharer.shared[1].path).existsSync(), isTrue);
    });
  });

  group('analytics', () {
    test(
      'started then finished carries range, rows bucket and outcome',
      () async {
        await insertCategory('c1', 'Groceries');
        await insertTx('a', DateTime(2026, 6, 10));
        await serviceAt(DateTime(2026, 6, 15))
            .export(range: ExportRange.quarter, labels: _labels());
        expect(
          [
            for (final e in events) <Object?>[e.type, e.props],
          ],
          <Object?>[
            <Object?>[
              AnalyticsEvent.exportStarted,
              <String, Object?>{'range': 'quarter'},
            ],
            <Object?>[
              AnalyticsEvent.exportFinished,
              <String, Object?>{
                'range': 'quarter',
                'rows': '1-10',
                'outcome': 'shared',
              },
            ],
          ],
        );
      },
    );

    test('row buckets 0, 1-10, 11-100 and 101+ at their edges', () async {
      await insertCategory('c1', 'Groceries');
      int inserted = 0;
      Future<void> fillTo(int count) async {
        for (; inserted < count; inserted++) {
          await insertTx('t$inserted', DateTime(2026, 6, 1 + inserted % 28));
        }
      }

      final ExportTransactionsService service = serviceAt(
        DateTime(2026, 6, 15),
      );
      for (final int count in <int>[0, 1, 10, 11, 100, 101]) {
        await fillTo(count);
        await service.export(range: ExportRange.month, labels: _labels());
      }
      expect(finishedProps('rows'), <String>[
        '0',
        '1-10',
        '1-10',
        '11-100',
        '11-100',
        '101+',
      ]);
    });

    test(
      'cancelled share is reported as cancelled and keeps the file',
      () async {
        await insertCategory('c1', 'Groceries');
        await insertTx('a', DateTime(2026, 6, 10));
        sharer.nextOutcome = FileShareOutcome.cancelled;
        final FileShareOutcome outcome = await serviceAt(DateTime(2026, 6, 15))
            .export(range: ExportRange.month, labels: _labels());
        expect(outcome, FileShareOutcome.cancelled);
        expect(finishedProps('outcome'), <String>['cancelled']);
        expect(File(sharer.shared.single.path).existsSync(), isTrue);
      },
    );

    test('a failing share sheet result is reported as failed', () async {
      await insertCategory('c1', 'Groceries');
      await insertTx('a', DateTime(2026, 6, 10));
      sharer.nextOutcome = FileShareOutcome.failed;
      final FileShareOutcome outcome = await serviceAt(DateTime(2026, 6, 15))
          .export(range: ExportRange.month, labels: _labels());
      expect(outcome, FileShareOutcome.failed);
      expect(finishedProps('outcome'), <String>['failed']);
      expect(finishedProps('rows'), <String>['1-10']);
    });

    test(
      'an exception while sharing is caught and reported as failed',
      () async {
        await insertCategory('c1', 'Groceries');
        await insertTx('a', DateTime(2026, 6, 10));
        final FileShareOutcome outcome = await serviceAt(
          DateTime(2026, 6, 15),
          _ThrowingSharer(),
        ).export(range: ExportRange.month, labels: _labels());
        expect(outcome, FileShareOutcome.failed);
        expect(events.map((e) => e.type).toList(), <String>[
          AnalyticsEvent.exportStarted,
          AnalyticsEvent.exportFinished,
        ]);
        expect(finishedProps('outcome'), <String>['failed']);
      },
    );

    test('with no partnership the export fails without sharing, still '
        'tracking started and finished with 0 rows', () async {
      current.clear();
      final FileShareOutcome outcome = await serviceAt(DateTime(2026, 6, 15))
          .export(range: ExportRange.all, labels: _labels());
      expect(outcome, FileShareOutcome.failed);
      expect(sharer.shared, isEmpty);
      expect(finishedProps('rows'), <String>['0']);
      expect(finishedProps('range'), <String>['all']);
      expect(finishedProps('outcome'), <String>['failed']);
    });
  });
}
