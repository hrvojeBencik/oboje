/// Where an install came from, read once from the store's install referrer.
///
/// Only these fixed values ever reach analytics: the raw referrer is never
/// sent, so a hand-made link cannot smuggle arbitrary text into Pulse.
enum InstallSource {
  instagram,
  tiktok,
  youtube,

  /// oboje.app/get (the website's buttons, and the partner invite message).
  website,

  /// Google Play's own search or browse (`utm_medium=organic`).
  organic,

  /// A referrer we do not recognise (another site, an ad network, a
  /// hand-made link).
  other,

  /// No referrer could be read: always on iOS, where the App Store keeps
  /// campaign data in App Store Connect and never gives it to the app, and
  /// on Android when the Play Store did not answer.
  unknown;

  /// The value of the `source` / `installSource` props.
  String get signal => name;

  static InstallSource? fromSignal(String? value) {
    for (final InstallSource s in values) {
      if (s.name == value) return s;
    }
    return null;
  }
}

/// A parsed install referrer: the [source] plus a short, sanitised
/// [medium] and [campaign] when the link carried them.
class InstallAttributionInfo {
  const InstallAttributionInfo(this.source, {this.medium, this.campaign});

  final InstallSource source;
  final String? medium;
  final String? campaign;

  /// Parses a Play Store install referrer such as
  /// `utm_source=instagram&utm_medium=bio&utm_campaign=profile`.
  ///
  /// `utm_source` is matched against the known networks (with common
  /// aliases such as `ig` or `yt`); anything else becomes
  /// [InstallSource.other]. Play's own `utm_source=google-play&
  /// utm_medium=organic` is [InstallSource.organic]. [medium] and
  /// [campaign] are kept only when they are short lowercase tokens
  /// (`[a-z0-9_-]`, at most 32 characters), so no free text is sent.
  factory InstallAttributionInfo.parseReferrer(String? referrer) {
    final String raw = referrer?.trim() ?? '';
    if (raw.isEmpty) return const InstallAttributionInfo(InstallSource.unknown);
    final Map<String, String> params = _query(raw);
    final String? source = params['utm_source']?.toLowerCase();
    final String? medium = _token(params['utm_medium']);
    final String? campaign = _token(params['utm_campaign']);
    if (source == null || source.isEmpty) {
      return const InstallAttributionInfo(InstallSource.other);
    }
    final InstallSource parsed = switch (source) {
      'instagram' || 'ig' => InstallSource.instagram,
      'tiktok' || 'tt' => InstallSource.tiktok,
      'youtube' || 'yt' => InstallSource.youtube,
      'website' => InstallSource.website,
      'google-play' ||
      '(not set)' when medium == 'organic' => InstallSource.organic,
      _ => InstallSource.other,
    };
    return InstallAttributionInfo(parsed, medium: medium, campaign: campaign);
  }

  /// The props of `install.attributed`.
  Map<String, Object?> toProps() => <String, Object?>{
    'source': source.signal,
    'medium': ?medium,
    'campaign': ?campaign,
  };

  static final RegExp _tokenPattern = RegExp(r'^[a-z0-9_-]{1,32}$');

  static String? _token(String? value) {
    final String? v = value?.trim().toLowerCase();
    if (v == null || !_tokenPattern.hasMatch(v)) return null;
    return v;
  }

  /// Splits `a=b&c=d`, tolerating a referrer that arrives URL-encoded once
  /// more (`utm_source%3Dinstagram%26...`) or with a leading `?`.
  static Map<String, String> _query(String raw) {
    String text = raw.startsWith('?') ? raw.substring(1) : raw;
    if (!text.contains('=') && text.contains('%3D')) {
      text = _decode(text);
    }
    final Map<String, String> out = <String, String>{};
    for (final String pair in text.split('&')) {
      final int eq = pair.indexOf('=');
      if (eq <= 0) continue;
      final String key = _decode(pair.substring(0, eq));
      out.putIfAbsent(key, () => _decode(pair.substring(eq + 1)));
    }
    return out;
  }

  static String _decode(String s) {
    try {
      return Uri.decodeQueryComponent(s);
    } on ArgumentError {
      return s;
    } on FormatException {
      return s;
    }
  }
}
