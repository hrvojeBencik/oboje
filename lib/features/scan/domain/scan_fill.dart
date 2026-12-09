/// What a receipt scan filled into the add-expense sheet. [serial] changes
/// with every scan so the sheet can tell a new result from the previous one
/// even when the fields are the same.
class ScanFill {
  const ScanFill({
    required this.amount,
    required this.date,
    required this.serial,
  });

  final bool amount;
  final bool date;
  final int serial;

  @override
  bool operator ==(Object other) =>
      other is ScanFill &&
      other.amount == amount &&
      other.date == date &&
      other.serial == serial;

  @override
  int get hashCode => Object.hash(amount, date, serial);
}
