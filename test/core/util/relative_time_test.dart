import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/util/relative_time.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  final DateTime now = DateTime.utc(2026, 3, 15, 12);

  test('under a minute reads as "just now"', () {
    expect(
      relativeTime(l10n, now.subtract(const Duration(seconds: 30)), now),
      'just now',
    );
  });

  test('a future time also reads as "just now"', () {
    expect(
      relativeTime(l10n, now.add(const Duration(minutes: 5)), now),
      'just now',
    );
  });

  test('minutes ago', () {
    expect(
      relativeTime(l10n, now.subtract(const Duration(minutes: 5)), now),
      '5 min ago',
    );
  });

  test('hours ago', () {
    expect(
      relativeTime(l10n, now.subtract(const Duration(hours: 2)), now),
      '2 h ago',
    );
  });

  test('exactly one day ago reads as "yesterday"', () {
    expect(
      relativeTime(l10n, now.subtract(const Duration(hours: 24)), now),
      'yesterday',
    );
  });

  test('several days ago', () {
    expect(
      relativeTime(l10n, now.subtract(const Duration(days: 3)), now),
      '3 days ago',
    );
  });
}
