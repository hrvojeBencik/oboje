import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/attribution/install_source.dart';

void main() {
  InstallAttributionInfo parse(String? r) =>
      InstallAttributionInfo.parseReferrer(r);

  test('recognises each network from the bio links', () {
    for (final (String referrer, InstallSource source)
        in <(String, InstallSource)>[
          (
            'utm_source=instagram&utm_medium=bio&utm_campaign=profile',
            InstallSource.instagram,
          ),
          ('utm_source=tiktok&utm_medium=bio', InstallSource.tiktok),
          ('utm_source=youtube&utm_medium=bio', InstallSource.youtube),
          ('utm_source=IG', InstallSource.instagram),
          ('utm_source=yt', InstallSource.youtube),
          ('utm_source=tt', InstallSource.tiktok),
          ('utm_source=website', InstallSource.website),
        ]) {
      expect(parse(referrer).source, source, reason: referrer);
    }
  });

  test('keeps medium and campaign as short tokens', () {
    final InstallAttributionInfo info = parse(
      'utm_source=instagram&utm_medium=bio&utm_campaign=Reel-12',
    );
    expect(info.toProps(), <String, Object?>{
      'source': 'instagram',
      'medium': 'bio',
      'campaign': 'reel-12',
    });
  });

  test('drops free text in medium and campaign', () {
    final InstallAttributionInfo info = parse(
      'utm_source=tiktok&utm_medium=a%20b&utm_campaign=${'x' * 40}',
    );
    expect(info.toProps(), <String, Object?>{'source': 'tiktok'});
  });

  test('Play organic installs are organic', () {
    expect(
      parse('utm_source=google-play&utm_medium=organic').source,
      InstallSource.organic,
    );
    expect(
      parse('utm_source=(not%20set)&utm_medium=organic').source,
      InstallSource.organic,
    );
  });

  test('unknown sources are other, never the raw value', () {
    final InstallAttributionInfo info = parse('utm_source=jane@example.com');
    expect(info.source, InstallSource.other);
    expect(info.toProps(), <String, Object?>{'source': 'other'});
    expect(parse('gclid=abc').source, InstallSource.other);
    expect(
      parse('utm_source=google-play&utm_medium=cpc').source,
      InstallSource.other,
    );
  });

  test('no referrer is unknown', () {
    expect(parse(null).source, InstallSource.unknown);
    expect(parse('  ').source, InstallSource.unknown);
  });

  test('accepts a doubly encoded referrer and a leading question mark', () {
    expect(
      parse('utm_source%3Dyoutube%26utm_medium%3Dbio').source,
      InstallSource.youtube,
    );
    expect(parse('?utm_source=tiktok').source, InstallSource.tiktok);
  });

  test('fromSignal round-trips and rejects junk', () {
    for (final InstallSource s in InstallSource.values) {
      expect(InstallSource.fromSignal(s.signal), s);
    }
    expect(InstallSource.fromSignal('facebook'), isNull);
    expect(InstallSource.fromSignal(null), isNull);
  });
}
