import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/features/finance/domain/csv_exporter.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';

CsvExportLabels labelsFor(String languageCode) {
  final AppLocalizations l10n = lookupAppLocalizations(Locale(languageCode));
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

const Category groceries = Category(
  id: 'c1',
  name: 'Groceries',
  icon: 'cart',
  color: '#4A6B5D',
  kind: CategoryKind.expense,
);
const Category salary = Category(
  id: 'c2',
  name: 'Salary',
  icon: 'wallet2',
  color: '#4A6B5D',
  kind: CategoryKind.income,
);
const Category settleUp = Category(
  id: 'sys',
  name: 'Settle up',
  icon: 'wallet',
  color: '#4A6B5D',
  kind: CategoryKind.expense,
);
const Fund holiday = Fund(id: 'f1', name: 'Holiday', icon: 'plane', balance: 0);

Transaction tx(
  String id,
  int amount,
  DateTime on, {
  TransactionType type = TransactionType.expense,
  String? categoryId = 'c1',
  String? fundId,
  Payer paidBy = Payer.user1,
  String? note,
  DateTime? warrantyUntil,
}) => Transaction(
  id: id,
  amount: amount,
  type: type,
  categoryId: categoryId,
  fundId: fundId,
  paidBy: paidBy,
  occurredOn: on,
  note: note,
  warrantyUntil: warrantyUntil,
  createdBy: 'u1',
  updatedAt: on,
);

CsvExportResult build(
  List<Transaction> transactions, {
  String currency = 'EUR',
  CsvExportLabels? labels,
  bool isUser1 = true,
  String? myName,
  String? partnerName,
  Set<String> receipts = const <String>{},
}) => CsvExporter.build(
  transactions: transactions,
  categories: const <Category>[groceries, salary, settleUp],
  funds: const <Fund>[holiday],
  receiptTransactionIds: receipts,
  currency: currency,
  labels: labels ?? labelsFor('en'),
  isUser1: isUser1,
  myName: myName,
  partnerName: partnerName,
);

List<String> bodyLines(CsvExportResult r) =>
    r.csv.substring(1).split('\r\n')..removeLast();

void main() {
  final DateTime day = DateTime(2026, 6, 10);

  group('header and framing', () {
    test('header uses the localized labels (English and Croatian)', () {
      expect(
        bodyLines(build(const <Transaction>[])).single,
        'Date,Type,Category,Title / Note,Amount,Currency,Paid by,Fund,'
        'Receipt,Warranty until',
      );
      expect(
        bodyLines(build(const <Transaction>[], labels: labelsFor('hr'))).single,
        'Datum,Vrsta,Kategorija,Naziv / Bilješka,Iznos,Valuta,Platio/la,Fond,'
        'Račun,Garancija do',
      );
    });

    test('type and yes/no cells are localized too', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, day, note: 'x'),
      ], labels: labelsFor('hr'));
      expect(bodyLines(r)[1], '2026-06-10,Trošak,Groceries,x,1.00,EUR,Ti,,Ne,');
    });

    test('starts with exactly one BOM, every line ends in CRLF, no bare LF '
        'outside quotes', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, day),
        tx('b', 200, day),
      ]);
      expect(r.csv.codeUnitAt(0), 0xFEFF);
      expect(r.csv.substring(1).contains('﻿'), isFalse);
      expect(r.csv.endsWith('\r\n'), isTrue);
      expect('\r\n'.allMatches(r.csv).length, 3);
      expect(r.csv.replaceAll('\r\n', '').contains('\n'), isFalse);
    });

    test('an empty range yields just the header row and no rows', () {
      final CsvExportResult r = build(const <Transaction>[]);
      expect(r.rowCount, 0);
      expect(r.exported, isEmpty);
      expect(bodyLines(r), hasLength(1));
    });
  });

  group('cell escaping', () {
    test('quotes cells with commas, quotes, newlines and carriage returns', () {
      expect(CsvExporter.escapeCell('a,b'), '"a,b"');
      expect(CsvExporter.escapeCell('say "hi"'), '"say ""hi"""');
      expect(CsvExporter.escapeCell('one\ntwo'), '"one\ntwo"');
      expect(CsvExporter.escapeCell('one\r\ntwo'), '"one\r\ntwo"');
      expect(CsvExporter.escapeCell('plain'), 'plain');
      expect(CsvExporter.escapeCell(''), '');
    });

    test('a note with comma, quote and newline survives in one cell', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, day, note: 'Milk, "bio"\nand eggs'),
      ]);
      expect(r.csv, contains(',"Milk, ""bio""\nand eggs",'));
    });

    test('formula guard prefixes = + - @ tab CR and leading spaces', () {
      expect(CsvExporter.escapeCell('=1+1'), "'=1+1");
      expect(CsvExporter.escapeCell('+1'), "'+1");
      expect(CsvExporter.escapeCell('-1'), "'-1");
      expect(CsvExporter.escapeCell('@SUM(A1)'), "'@SUM(A1)");
      expect(CsvExporter.escapeCell('\tx'), "'\tx");
      expect(CsvExporter.escapeCell('\rx'), '"\'\rx"');
      expect(CsvExporter.escapeCell(' =1'), "' =1");
      expect(CsvExporter.escapeCell('   +1'), "'   +1");
      expect(CsvExporter.escapeCell(' \t-1'), "' \t-1");
    });

    test('formula guard leaves safe text alone', () {
      expect(CsvExporter.escapeCell('a=b'), 'a=b');
      expect(CsvExporter.escapeCell('1-2'), '1-2');
      expect(CsvExporter.escapeCell('   '), '   ');
      expect(CsvExporter.escapeCell('plain text'), 'plain text');
    });

    test('a guarded cell that also needs quotes gets both', () {
      expect(CsvExporter.escapeCell('=A1,B1'), '"\'=A1,B1"');
    });

    test('guard is applied to note, category and fund names but never to '
        'amount, date or currency', () {
      final CsvExportResult r = CsvExporter.build(
        transactions: <Transaction>[
          tx('a', 1500, day, note: '=cmd', categoryId: 'cx'),
          tx(
            'b',
            1500,
            day,
            type: TransactionType.fundDeposit,
            categoryId: null,
            fundId: 'fx',
          ),
        ],
        categories: const <Category>[
          Category(
            id: 'cx',
            name: '-Evil',
            icon: 'cart',
            color: '#000000',
            kind: CategoryKind.expense,
          ),
        ],
        funds: const <Fund>[
          Fund(id: 'fx', name: '@fund', icon: 'plane', balance: 0),
        ],
        receiptTransactionIds: const <String>{},
        currency: 'EUR',
        labels: labelsFor('en'),
        isUser1: true,
      );
      final List<String> lines = bodyLines(r);
      expect(lines[1], contains("'-Evil,'=cmd,15.00,EUR"));
      expect(lines[2], contains(",'@fund,"));
      // Amount, date and currency columns are untouched.
      expect(lines[1], startsWith('2026-06-10,Expense,'));
    });
  });

  group('amounts', () {
    test('EUR uses 2 decimals, JPY 0 and KWD 3', () {
      expect(CsvExporter.formatAmount(123456, currency: 'EUR'), '1234.56');
      expect(CsvExporter.formatAmount(100, currency: 'EUR'), '1.00');
      expect(CsvExporter.formatAmount(0, currency: 'EUR'), '0.00');
      expect(CsvExporter.formatAmount(7, currency: 'EUR'), '0.07');
      expect(CsvExporter.formatAmount(123456, currency: 'JPY'), '123456');
      expect(CsvExporter.formatAmount(0, currency: 'JPY'), '0');
      expect(CsvExporter.formatAmount(1234567, currency: 'KWD'), '1234.567');
      expect(CsvExporter.formatAmount(5, currency: 'KWD'), '0.005');
      expect(CsvExporter.formatAmount(1000, currency: 'KWD'), '1.000');
    });

    test('never uses a thousands separator or a comma decimal', () {
      final String s = CsvExporter.formatAmount(123456789, currency: 'EUR');
      expect(s, '1234567.89');
      expect(s.contains(','), isFalse);
    });

    test('rows carry the currency digits and code of the partnership', () {
      expect(
        bodyLines(build(<Transaction>[tx('a', 1250, day)], currency: 'KWD'))[1],
        contains(',1.250,KWD,'),
      );
      expect(
        bodyLines(build(<Transaction>[tx('a', 1250, day)], currency: 'JPY'))[1],
        contains(',1250,JPY,'),
      );
      expect(
        bodyLines(build(<Transaction>[tx('a', 1250, day)]))[1],
        contains(',12.50,EUR,'),
      );
    });
  });

  group('which rows are exported', () {
    test('settlements and the system category are excluded', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, day),
        tx('b', 200, day, type: TransactionType.settlement),
        tx('c', 300, day, categoryId: 'sys'),
      ]);
      expect(r.exported.map((Transaction t) => t.id), <String>['a']);
      expect(r.rowCount, 1);
      expect(bodyLines(r), hasLength(2));
    });

    test('income and fund moves are included with their type', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, day),
        tx('b', 250000, day, type: TransactionType.income, categoryId: 'c2'),
        tx(
          'c',
          5000,
          day,
          type: TransactionType.fundDeposit,
          categoryId: null,
          fundId: 'f1',
          paidBy: Payer.shared,
        ),
        tx(
          'd',
          2000,
          day,
          type: TransactionType.fundWithdrawal,
          categoryId: null,
          fundId: 'f1',
          paidBy: Payer.shared,
        ),
      ]);
      final List<String> lines = bodyLines(r);
      expect(lines, hasLength(5));
      expect(lines[1], startsWith('2026-06-10,Expense,Groceries,'));
      expect(lines[2], startsWith('2026-06-10,Income,Salary,'));
      expect(lines[2], contains(',2500.00,EUR,'));
      expect(
        lines[3],
        '2026-06-10,Fund deposit,,,50.00,EUR,Shared,Holiday,No,',
      );
      expect(
        lines[4],
        '2026-06-10,Fund withdrawal,,,20.00,EUR,Shared,Holiday,No,',
      );
    });

    test('rows are sorted by date, then id', () {
      final CsvExportResult r = build(<Transaction>[
        tx('z', 100, DateTime(2026, 6, 3)),
        tx('b', 100, DateTime(2026, 6, 1)),
        tx('a', 100, DateTime(2026, 6, 1)),
      ]);
      expect(r.exported.map((Transaction t) => t.id), <String>['a', 'b', 'z']);
    });

    test('a category or fund that no longer exists exports as empty', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, day, categoryId: 'gone'),
        tx(
          'b',
          100,
          day,
          type: TransactionType.fundDeposit,
          categoryId: null,
          fundId: 'gone',
        ),
      ]);
      final List<String> lines = bodyLines(r);
      expect(lines[1], '2026-06-10,Expense,,,1.00,EUR,You,,No,');
      expect(lines[2], '2026-06-10,Fund deposit,,,1.00,EUR,You,,No,');
    });
  });

  group('paid by', () {
    test('uses first names mapped through who user1 is', () {
      final List<Transaction> txs = <Transaction>[
        tx('a', 100, day, paidBy: Payer.user1),
        tx('b', 100, day, paidBy: Payer.user2),
        tx('c', 100, day, paidBy: Payer.shared),
      ];
      final List<String> asUser1 = bodyLines(
        build(txs, myName: 'Hrvoje', partnerName: 'Ana'),
      );
      expect(asUser1[1], contains(',Hrvoje,'));
      expect(asUser1[2], contains(',Ana,'));
      expect(asUser1[3], contains(',Shared,'));

      final List<String> asUser2 = bodyLines(
        build(txs, isUser1: false, myName: 'Ana', partnerName: 'Hrvoje'),
      );
      expect(asUser2[1], contains(',Hrvoje,'));
      expect(asUser2[2], contains(',Ana,'));
    });

    test('falls back to You and the former-partner label without names', () {
      final List<Transaction> txs = <Transaction>[
        tx('a', 100, day, paidBy: Payer.user1),
        tx('b', 100, day, paidBy: Payer.user2),
      ];
      final List<String> lines = bodyLines(build(txs, myName: '  '));
      expect(lines[1], contains(',You,'));
      expect(lines[2], contains(',Former partner,'));
    });
  });

  group('receipt and warranty columns', () {
    test('receipt is Yes only for transactions with an attachment', () {
      final List<String> lines = bodyLines(
        build(
          <Transaction>[tx('a', 100, day), tx('b', 100, day)],
          receipts: <String>{'b'},
        ),
      );
      expect(lines[1], endsWith(',No,'));
      expect(lines[2], endsWith(',Yes,'));
    });

    test('warranty date is ISO and empty when there is none', () {
      final List<String> lines = bodyLines(
        build(<Transaction>[
          tx('a', 100, day, warrantyUntil: DateTime(2028, 1, 5)),
          tx('b', 100, day),
        ]),
      );
      expect(lines[1], endsWith(',2028-01-05'));
      expect(lines[2], endsWith(',No,'));
    });

    test('dates are zero padded and date-only', () {
      final CsvExportResult r = build(<Transaction>[
        tx('a', 100, DateTime(2026, 1, 2, 23, 59)),
      ]);
      expect(bodyLines(r)[1], startsWith('2026-01-02,'));
    });
  });

  group('ExportRange', () {
    test('month bounds cover the first and last day of the month', () {
      for (final DateTime today in <DateTime>[
        DateTime(2026, 2, 1),
        DateTime(2026, 2, 28, 23, 59),
        DateTime(2024, 2, 29),
      ]) {
        final b = ExportRange.month.queryBounds(today);
        expect(b.from, DateTime(today.year, today.month));
        expect(b.toExclusive, DateTime(today.year, today.month + 1));
      }
      expect(
        ExportRange.month.queryBounds(DateTime(2026, 12, 31)).toExclusive,
        DateTime(2027),
      );
    });

    test('quarter reaches back two full months, across a year change', () {
      expect(ExportRange.quarter.queryBounds(DateTime(2026, 1, 20)), (
        from: DateTime(2025, 11),
        toExclusive: DateTime(2026, 2),
      ));
      expect(ExportRange.quarter.queryBounds(DateTime(2026, 3, 31)), (
        from: DateTime(2026, 1),
        toExclusive: DateTime(2026, 4),
      ));
    });

    test('year runs January to December of the current year', () {
      expect(ExportRange.year.queryBounds(DateTime(2026, 12, 31)), (
        from: DateTime(2026),
        toExclusive: DateTime(2027),
      ));
    });

    test('all has no bounds', () {
      expect(ExportRange.all.queryBounds(DateTime(2026, 6, 15)), (
        from: null,
        toExclusive: null,
      ));
    });

    test('file names span the range up to today; all spans the rows', () {
      final DateTime today = DateTime(2026, 1, 9, 18);
      expect(
        ExportRange.month.fileName(today, const <Transaction>[]),
        'oboje-expenses-2026-01-01-2026-01-09.csv',
      );
      expect(
        ExportRange.quarter.fileName(today, const <Transaction>[]),
        'oboje-expenses-2025-11-01-2026-01-09.csv',
      );
      expect(
        ExportRange.year.fileName(today, const <Transaction>[]),
        'oboje-expenses-2026-01-01-2026-01-09.csv',
      );
      expect(
        ExportRange.all.fileName(today, const <Transaction>[]),
        'oboje-expenses-2026-01-09-2026-01-09.csv',
      );
      expect(
        ExportRange.all.fileName(today, <Transaction>[
          tx('a', 1, DateTime(2024, 3, 2, 15)),
          tx('b', 1, DateTime(2025, 12, 31)),
        ]),
        'oboje-expenses-2024-03-02-2025-12-31.csv',
      );
    });

    test('analytics names are month, quarter, year and all', () {
      expect(
        ExportRange.values.map((ExportRange r) => r.analyticsName),
        <String>['month', 'quarter', 'year', 'all'],
      );
    });

    test('row buckets sit on their boundaries', () {
      const Map<int, String> expected = <int, String>{
        -1: '0',
        0: '0',
        1: '1-10',
        10: '1-10',
        11: '11-100',
        100: '11-100',
        101: '101+',
        5000: '101+',
      };
      expected.forEach((int rows, String bucket) {
        expect(CsvExporter.rowBucket(rows), bucket, reason: '$rows rows');
      });
    });
  });
}
