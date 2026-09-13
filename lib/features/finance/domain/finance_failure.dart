/// A domain-level rule violation raised by
/// `FinanceRepository` (repositories/finance_repository.dart), e.g.
/// deleting a category still referenced by transactions. [code] is a
/// stable, machine-checkable string (`category_in_use`, `fund_not_empty`,
/// `fund_in_use`, `insufficient_funds`) that the presentation layer maps
/// to a localized message.
class FinanceFailure implements Exception {
  const FinanceFailure(this.code);

  final String code;

  @override
  String toString() => 'FinanceFailure($code)';

  @override
  bool operator ==(Object other) =>
      other is FinanceFailure && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
