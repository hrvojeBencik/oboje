/// The user's notification choices, stored server-side in
/// `notification_prefs` so the `notify-partner` function can respect them.
class NotificationPrefs {
  const NotificationPrefs({
    this.enabled = true,
    this.lists = true,
    this.expenses = true,
    this.calendar = true,
    this.thanks = true,
    this.quietStartMinutes = 22 * 60,
    this.quietEndMinutes = 7 * 60,
  });

  final bool enabled;
  final bool lists;
  final bool expenses;
  final bool calendar;

  /// Partner thank-yous ("Ana says thanks for the groceries").
  final bool thanks;

  /// Quiet hours as minutes after midnight (local time of the user); the
  /// window may wrap midnight (22:00 to 07:00). Equal values mean none.
  final int quietStartMinutes;
  final int quietEndMinutes;

  NotificationPrefs copyWith({
    bool? enabled,
    bool? lists,
    bool? expenses,
    bool? calendar,
    bool? thanks,
    int? quietStartMinutes,
    int? quietEndMinutes,
  }) => NotificationPrefs(
    enabled: enabled ?? this.enabled,
    lists: lists ?? this.lists,
    expenses: expenses ?? this.expenses,
    calendar: calendar ?? this.calendar,
    thanks: thanks ?? this.thanks,
    quietStartMinutes: quietStartMinutes ?? this.quietStartMinutes,
    quietEndMinutes: quietEndMinutes ?? this.quietEndMinutes,
  );

  /// "HH:MM" as Postgres `time` accepts it.
  static String formatTime(int minutes) {
    final String h = (minutes ~/ 60).toString().padLeft(2, '0');
    final String m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Parses "HH:MM" or "HH:MM:SS".
  static int parseTime(String time) {
    final List<String> parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.enabled == enabled &&
      other.lists == lists &&
      other.expenses == expenses &&
      other.calendar == calendar &&
      other.thanks == thanks &&
      other.quietStartMinutes == quietStartMinutes &&
      other.quietEndMinutes == quietEndMinutes;

  @override
  int get hashCode => Object.hash(
    enabled,
    lists,
    expenses,
    calendar,
    thanks,
    quietStartMinutes,
    quietEndMinutes,
  );
}
