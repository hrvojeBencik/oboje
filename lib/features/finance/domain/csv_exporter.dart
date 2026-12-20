import '../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../core/db/date_only.dart';
import '../../../core/util/money.dart' show currencyDigits;
import 'entities/category.dart';
import 'entities/fund.dart';
import 'entities/transaction.dart';
import 'monthly_budget.dart';

/// Date ranges offered in the "Export transactions" sheet.
enum ExportRange {
  month,
  quarter,
  year,
  all;

  /// Analytics property value (`month` | `quarter` | `year` | `all`).
  String get analyticsName => name;

  /// Half-open `[from, toExclusive)` query bounds for [today], or `null`
  /// bounds for [all].
  ({DateTime? from, DateTime? toExclusive}) queryBounds(DateTime today) {
    final DateTime d = dateOnly(today);
    return switch (this) {
      ExportRange.month => (
        from: DateTime(d.year, d.month),
        toExclusive: DateTime(d.year, d.month + 1),
      ),
      ExportRange.quarter => (
        from: DateTime(d.year, d.month - 2),
        toExclusive: DateTime(d.year, d.month + 1),
      ),
      ExportRange.year => (
        from: DateTime(d.year),
        toExclusive: DateTime(d.year + 1),
      ),
      ExportRange.all => (from: null, toExclusive: null),
    };
  }

  /// Export file name `oboje-expenses-<yyyy-MM-dd>-<yyyy-MM-dd>.csv`.
  String fileName(DateTime today, Iterable<Transaction> exported) {
    final DateTime d = dateOnly(today);
    final (DateTime start, DateTime end) = switch (this) {
      ExportRange.month => (DateTime(d.year, d.month), d),
      ExportRange.quarter => (DateTime(d.year, d.month - 2), d),
      ExportRange.year => (DateTime(d.year), d),
      ExportRange.all => _spanOf(exported, fallback: d),
    };
    return 'oboje-expenses-${_isoDate(start)}-${_isoDate(end)}.csv';
  }

  static (DateTime, DateTime) _spanOf(
    Iterable<Transaction> exported, {
    required DateTime fallback,
  }) {
    DateTime? minDate;
    DateTime? maxDate;
    for (final Transaction t in exported) {
      final DateTime day = dateOnly(t.occurredOn);
      if (minDate == null || day.isBefore(minDate)) minDate = day;
      if (maxDate == null || day.isAfter(maxDate)) maxDate = day;
    }
    return (minDate ?? fallback, maxDate ?? fallback);
  }
}

/// Localized header and cell labels supplied to [CsvExporter] so it remains
/// pure Dart without needing a `BuildContext`.
class CsvExportLabels {
  const CsvExportLabels({
    required this.colDate,
    required this.colType,
    required this.colCategory,
    required this.colNote,
    required this.colAmount,
    required this.colCurrency,
    required this.colPaidBy,
    required this.colFund,
    required this.colReceipt,
    required this.colWarrantyUntil,
    required this.typeExpense,
    required this.typeIncome,
    required this.typeFundDeposit,
    required this.typeFundWithdrawal,
    required this.payerShared,
    required this.payerMe,
    required this.payerPartnerFallback,
    required this.yes,
    required this.no,
  });

  final String colDate;
  final String colType;
  final String colCategory;
  final String colNote;
  final String colAmount;
  final String colCurrency;
  final String colPaidBy;
  final String colFund;
  final String colReceipt;
  final String colWarrantyUntil;
  final String typeExpense;
  final String typeIncome;
  final String typeFundDeposit;
  final String typeFundWithdrawal;
  final String payerShared;
  final String payerMe;
  final String payerPartnerFallback;
  final String yes;
  final String no;
}

/// Result of [CsvExporter.build].
class CsvExportResult {
  const CsvExportResult({required this.csv, required this.exported});

  /// Full UTF-8 CSV content prefixed with BOM (`\uFEFF`), CRLF line endings.
  final String csv;

  /// The transactions that were included in [csv] (excluding settlements and
  /// system categories).
  final List<Transaction> exported;

  int get rowCount => exported.length;
}

/// Pure RFC 4180 CSV builder for transactions: UTF-8 BOM, comma separator,
/// dot decimals matching `currencyDigits`, formula-injection guard covering
/// `=`, `+`, `-`, `@`, `\t`, `\r` and leading spaces, no split column,
/// settlements and system categories excluded.
abstract final class CsvExporter {
  static const String utf8Bom = '\uFEFF';

  /// Analytics row-count bucket (`0` | `1-10` | `11-100` | `101+`).
  static String rowBucket(int count) {
    if (count <= 0) return '0';
    if (count <= 10) return '1-10';
    if (count <= 100) return '11-100';
    return '101+';
  }

  /// Formats [minorUnits] as a plain dot-decimal number with
  /// `currencyDigits(currency)` fraction digits and no thousands separator.
  static String formatAmount(int minorUnits, {required String currency}) {
    final int digits = currencyDigits(currency);
    final String sign = minorUnits < 0 ? '-' : '';
    final int abs = minorUnits.abs();
    if (digits == 0) return '$sign$abs';
    int scale = 1;
    for (int i = 0; i < digits; i++) {
      scale *= 10;
    }
    final int whole = abs ~/ scale;
    final String frac = (abs % scale).toString().padLeft(digits, '0');
    return '$sign$whole.$frac';
  }

  /// Escapes one CSV cell per RFC 4180. When [guardFormula] is true, prefixes
  /// `'` if the text begins with `=`, `+`, `-`, `@`, `\t`, `\r`, or leading
  /// whitespace followed by `=`, `+`, `-`, `@`.
  static String escapeCell(String value, {bool guardFormula = true}) {
    String safe = value;
    if (guardFormula && _needsFormulaGuard(safe)) {
      safe = "'$safe";
    }
    final bool needsQuotes =
        safe.contains(',') ||
        safe.contains('"') ||
        safe.contains('\n') ||
        safe.contains('\r');
    if (!needsQuotes) return safe;
    return '"${safe.replaceAll('"', '""')}"';
  }

  static bool _needsFormulaGuard(String value) {
    if (value.isEmpty) return false;
    final String first = value[0];
    if (first == '=' ||
        first == '+' ||
        first == '-' ||
        first == '@' ||
        first == '\t' ||
        first == '\r') {
      return true;
    }
    final String trimmed = value.trimLeft();
    if (trimmed.isEmpty) return false;
    final String lead = trimmed[0];
    return lead == '=' || lead == '+' || lead == '-' || lead == '@';
  }

  /// Builds the CSV string and filtered transaction list.
  static CsvExportResult build({
    required Iterable<Transaction> transactions,
    required Iterable<Category> categories,
    required Iterable<Fund> funds,
    required Set<String> receiptTransactionIds,
    required String currency,
    required CsvExportLabels labels,
    required bool isUser1,
    String? myName,
    String? partnerName,
  }) {
    final Set<String> excludedCategories = excludedSpendingCategoryIds(
      categories,
    );
    final Map<String, String> categoryNames = <String, String>{
      for (final Category c in categories) c.id: c.name,
    };
    final Map<String, String> fundNames = <String, String>{
      for (final Fund f in funds) f.id: f.name,
    };

    final List<Transaction> rows =
        <Transaction>[
          for (final Transaction t in transactions)
            if (t.type != TransactionType.settlement &&
                !excludedCategories.contains(t.categoryId))
              t,
        ]..sort((Transaction a, Transaction b) {
          final int byDate = dateOnly(a.occurredOn)
              .compareTo(dateOnly(b.occurredOn));
          return byDate != 0 ? byDate : a.id.compareTo(b.id);
        });

    final StringBuffer out = StringBuffer(utf8Bom);
    out.write(
      _line(<String>[
        escapeCell(labels.colDate),
        escapeCell(labels.colType),
        escapeCell(labels.colCategory),
        escapeCell(labels.colNote),
        escapeCell(labels.colAmount),
        escapeCell(labels.colCurrency),
        escapeCell(labels.colPaidBy),
        escapeCell(labels.colFund),
        escapeCell(labels.colReceipt),
        escapeCell(labels.colWarrantyUntil),
      ]),
    );

    final String selfLabel = (myName != null && myName.trim().isNotEmpty)
        ? myName.trim()
        : labels.payerMe;
    final String otherLabel =
        (partnerName != null && partnerName.trim().isNotEmpty)
        ? partnerName.trim()
        : labels.payerPartnerFallback;

    for (final Transaction t in rows) {
      final String typeLabel = switch (t.type) {
        TransactionType.expense => labels.typeExpense,
        TransactionType.income => labels.typeIncome,
        TransactionType.fundDeposit => labels.typeFundDeposit,
        TransactionType.fundWithdrawal => labels.typeFundWithdrawal,
        TransactionType.settlement => '',
      };
      final String payerLabel = switch (t.paidBy) {
        Payer.shared => labels.payerShared,
        Payer.user1 => isUser1 ? selfLabel : otherLabel,
        Payer.user2 => isUser1 ? otherLabel : selfLabel,
      };
      final String category = t.categoryId == null
          ? ''
          : (categoryNames[t.categoryId!] ?? '');
      final String fund = t.fundId == null ? '' : (fundNames[t.fundId!] ?? '');
      final String receipt = receiptTransactionIds.contains(t.id)
          ? labels.yes
          : labels.no;
      final String warranty = t.warrantyUntil == null
          ? ''
          : _isoDate(t.warrantyUntil!);

      out.write(
        _line(<String>[
          escapeCell(_isoDate(t.occurredOn), guardFormula: false),
          escapeCell(typeLabel),
          escapeCell(category),
          escapeCell(t.note ?? ''),
          escapeCell(
            formatAmount(t.amount, currency: currency),
            guardFormula: false,
          ),
          escapeCell(currency, guardFormula: false),
          escapeCell(payerLabel),
          escapeCell(fund),
          escapeCell(receipt),
          escapeCell(warranty, guardFormula: false),
        ]),
      );
    }

    return CsvExportResult(csv: out.toString(), exported: rows);
  }

  static String _line(List<String> cells) => '${cells.join(',')}\r\n';
}

String _isoDate(DateTime date) {
  final DateTime d = dateOnly(date);
  final String y = d.year.toString().padLeft(4, '0');
  final String m = d.month.toString().padLeft(2, '0');
  final String day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}
