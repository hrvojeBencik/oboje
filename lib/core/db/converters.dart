import 'package:drift/drift.dart';

/// Status of a partnership between two users.
enum PartnershipStatus { pending, active, archived }

/// Whether a list is a simple checklist or a complex planning list.
enum ListType { simple, complex }

/// The kind of row an [Attachment] belongs to.
enum AttachmentParent { listItem, transaction }

/// Whether a category is used for expenses or income.
enum CategoryKind { expense, income }

/// The kind of money movement a transaction represents. [settlement] is a
/// transfer between partners written by 1.0's "Settle up" (1.1 no longer
/// creates them, but old rows still sync) — it is never spend or income, so it is excluded from
/// `MonthSummary.spend`/`income` (see `DriftFinanceRepository._summarize`)
/// and never appears as a `recurring_rules.type`.
enum TransactionType {
  expense,
  income,
  fundDeposit,
  fundWithdrawal,
  settlement,
}

/// Who paid for a transaction.
enum Payer { user1, user2, shared }

/// How often a recurring rule repeats.
enum Frequency { weekly, monthly, yearly }

/// How an event repeats; occurrences are computed on the device.
enum RepeatRule { never, daily, weekly, everyTwoWeeks, monthly, yearly }

/// The operation a queued outbox row represents.
///
/// - [upsert]: the payload is a whole row; sent as an upsert. Used for
///   newly created rows, and by outbox rows written by older app versions
///   (which held a full snapshot for every edit).
/// - [update]: the payload holds only `id`, `updated_at` and the columns the
///   edit changed; sent as an UPDATE by id so concurrent edits to other
///   columns of the same row are not overwritten.
/// - [delete]: soft delete.
enum OutboxOp { upsert, update, delete }

/// Converts `camelCase` enum member names to `snake_case` strings so the
/// values stored locally match the Postgres schema used in M1 sync.
String enumNameToSnakeCase(String name) {
  final buffer = StringBuffer();
  for (final rune in name.runes) {
    final char = String.fromCharCode(rune);
    final lower = char.toLowerCase();
    if (char != lower) {
      buffer
        ..write('_')
        ..write(lower);
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

/// Converts `snake_case` strings back to the `camelCase` enum member name.
String snakeCaseToEnumName(String snakeCase) {
  final parts = snakeCase.split('_');
  final buffer = StringBuffer(parts.first);
  for (final part in parts.skip(1)) {
    if (part.isEmpty) continue;
    buffer
      ..write(part[0].toUpperCase())
      ..write(part.substring(1));
  }
  return buffer.toString();
}

/// A [TypeConverter] that stores an enum as the `snake_case` form of its
/// `camelCase` member name (e.g. `fundDeposit` -> `fund_deposit`).
class SnakeCaseEnumConverter<T extends Enum> extends TypeConverter<T, String>
    with JsonTypeConverter<T, String> {
  const SnakeCaseEnumConverter(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) => values.byName(snakeCaseToEnumName(fromDb));

  @override
  String toSql(T value) => enumNameToSnakeCase(value.name);
}

const partnershipStatusConverter = SnakeCaseEnumConverter<PartnershipStatus>(
  PartnershipStatus.values,
);
const listTypeConverter = SnakeCaseEnumConverter<ListType>(ListType.values);
const attachmentParentConverter = SnakeCaseEnumConverter<AttachmentParent>(
  AttachmentParent.values,
);
const categoryKindConverter = SnakeCaseEnumConverter<CategoryKind>(
  CategoryKind.values,
);
const transactionTypeConverter = SnakeCaseEnumConverter<TransactionType>(
  TransactionType.values,
);
const payerConverter = SnakeCaseEnumConverter<Payer>(Payer.values);
const frequencyConverter = SnakeCaseEnumConverter<Frequency>(Frequency.values);
const outboxOpConverter = SnakeCaseEnumConverter<OutboxOp>(OutboxOp.values);
const repeatRuleConverter = SnakeCaseEnumConverter<RepeatRule>(
  RepeatRule.values,
);
