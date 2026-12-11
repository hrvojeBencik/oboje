import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/finance/domain/csv_exporter.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';

void main() {
  const CsvExportLabels labels = CsvExportLabels(
    colDate: 'Date',
    colType: 'Type',
    colCategory: 'Category',
    colNote: 'Title / Note',
    colAmount: 'Amount',
    colCurrency: 'Currency',
    colPaidBy: 'Paid by',
    colFund: 'Fund',
    colReceipt: 'Receipt',
    colWarrantyUntil: 'Warranty until',
    typeExpense: 'Expense',
    typeIncome: 'Income',
    typeFundDeposit: 'Fund deposit',
    typeFundWithdrawal: 'Fund withdrawal',
    payerShared: 'Shared',
    payerMe: 'You',
    payerPartnerFallback: 'Partner',
    yes: 'Yes',
    no: 'No',
  );

  const Category groceries = Category(
    id: 'c1',
    name: 'Groceries',
    icon: 'cart',
    color: '#4A6B5D',
    kind: CategoryKind.expense,
  );
  const Category settleUp = Category(
    id: 'sys',
    name: 'Settle up',
    icon: 'wallet',
    color: '#4A6B5D',
    kind: CategoryKind.expense,
  );
  const Fund holiday = Fund(
    id: 'f1',
    name: 'Holiday',
    icon: 'plane',
    balance: 50000,
  );

  Transaction tx({
    required String id,
    required int amount,
    required DateTime on,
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

  test('writes UTF-8 BOM, localized 10-column header (no split), RFC 4180 '
      'quoting, newlines, and excludes settlements & system categories', () {
    final CsvExportResult result = CsvExporter.build(
      transactions: <Transaction>[
        tx(
          id: 't1',
          amount: 123450,
          on: DateTime(2026, 6, 2),
          note: 'Line 1,\n"quoted"',
          warrantyUntil: DateTime(2028, 6, 2),
        ),
        tx(
          id: 't2',
          amount: 5000,
          on: DateTime(2026, 6, 1),
          type: TransactionType.fundDeposit,
          categoryId: null,
          fundId: 'f1',
          paidBy: Payer.shared,
        ),
        // Excluded settlement and system category.
        tx(
          id: 't3',
          amount: 9999,
          on: DateTime(2026, 6, 3),
          type: TransactionType.settlement,
        ),
        tx(id: 't4', amount: 8888, on: DateTime(2026, 6, 4), categoryId: 'sys'),
      ],
      categories: <Category>[groceries, settleUp],
      funds: <Fund>[holiday],
      receiptTransactionIds: const <String>{'t1'},
      currency: 'EUR',
      labels: labels,
      isUser1: true,
      myName: 'Hrvoje',
      partnerName: 'Ana',
    );

    expect(result.rowCount, 2);
    expect(result.csv.startsWith(CsvExporter.utf8Bom), isTrue);

    final String body = result.csv.substring(1);
    expect(
      body,
      startsWith(
        'Date,Type,Category,Title / Note,Amount,Currency,Paid by,Fund,'
        'Receipt,Warranty until\r\n',
      ),
    );
    expect(body, isNot(contains('Split')));
    // Fund deposit comes first (2026-06-01), then expense (2026-06-02).
    expect(
      body,
      contains('2026-06-01,Fund deposit,,,50.00,EUR,Shared,Holiday,No,\r\n'),
    );
    expect(
      body,
      contains(
        '2026-06-02,Expense,Groceries,"Line 1,\n""quoted""",1234.50,EUR,Hrvoje,,Yes,2028-06-02\r\n',
      ),
    );
  });

  test('guards formula injection including =, +, -, @, tab, CR and leading '
      'spaces', () {
    expect(CsvExporter.escapeCell('=SUM(A1:A2)'), "'=SUM(A1:A2)");
    expect(CsvExporter.escapeCell('+1+2'), "'+1+2");
    expect(CsvExporter.escapeCell('-10'), "'-10");
    expect(CsvExporter.escapeCell('@cmd'), "'@cmd");
    expect(CsvExporter.escapeCell('\t=1'), "'\t=1");
    expect(CsvExporter.escapeCell('\r=1'), '"\'\r=1"');
    expect(CsvExporter.escapeCell('  =1+1'), "'  =1+1");
    expect(CsvExporter.escapeCell('   @foo'), "'   @foo");
    expect(CsvExporter.escapeCell('Normal note'), 'Normal note');
  });

  test('formats decimals per currencyDigits for EUR, JPY, and KWD', () {
    expect(CsvExporter.formatAmount(4250, currency: 'EUR'), '42.50');
    expect(CsvExporter.formatAmount(5, currency: 'EUR'), '0.05');
    expect(CsvExporter.formatAmount(1200, currency: 'JPY'), '1200');
    expect(CsvExporter.formatAmount(1250, currency: 'KWD'), '1.250');
  });

  test('computes ExportRange query bounds, filenames and row buckets', () {
    final DateTime today = DateTime(2026, 6, 15, 14, 30);

    expect(ExportRange.month.queryBounds(today), (
      from: DateTime(2026, 6, 1),
      toExclusive: DateTime(2026, 7, 1),
    ));
    expect(ExportRange.quarter.queryBounds(today), (
      from: DateTime(2026, 4, 1),
      toExclusive: DateTime(2026, 7, 1),
    ));
    expect(ExportRange.year.queryBounds(today), (
      from: DateTime(2026, 1, 1),
      toExclusive: DateTime(2027, 1, 1),
    ));
    expect(ExportRange.all.queryBounds(today), (from: null, toExclusive: null));

    expect(
      ExportRange.month.fileName(today, const <Transaction>[]),
      'oboje-expenses-2026-06-01-2026-06-15.csv',
    );
    expect(
      ExportRange.quarter.fileName(today, const <Transaction>[]),
      'oboje-expenses-2026-04-01-2026-06-15.csv',
    );
    expect(
      ExportRange.year.fileName(today, const <Transaction>[]),
      'oboje-expenses-2026-01-01-2026-06-15.csv',
    );
    expect(
      ExportRange.all.fileName(today, <Transaction>[
        tx(id: 'a', amount: 100, on: DateTime(2025, 2, 10)),
        tx(id: 'b', amount: 100, on: DateTime(2026, 5, 20)),
      ]),
      'oboje-expenses-2025-02-10-2026-05-20.csv',
    );

    expect(CsvExporter.rowBucket(0), '0');
    expect(CsvExporter.rowBucket(1), '1-10');
    expect(CsvExporter.rowBucket(10), '1-10');
    expect(CsvExporter.rowBucket(11), '11-100');
    expect(CsvExporter.rowBucket(100), '11-100');
    expect(CsvExporter.rowBucket(101), '101+');
  });
}
