/// Strips whitespace and any `+build` / `-pre` suffix from [version] so
/// `'1.1.0+12'` and `'1.1.0'` compare and look up as `'1.1.0'`.
String normalizeVersion(String version) {
  final String trimmed = version.trim();
  final int plus = trimmed.indexOf('+');
  final String withoutBuild = plus == -1 ? trimmed : trimmed.substring(0, plus);
  final int dash = withoutBuild.indexOf('-');
  return dash == -1 ? withoutBuild : withoutBuild.substring(0, dash);
}

/// Compares two dotted numeric versions (`major.minor.patch`, missing parts
/// default to `0`). Returns `< 0` when [a] is older than [b], `0` when equal,
/// and `> 0` when [a] is newer than [b].
int compareVersions(String a, String b) {
  final List<int> pa = _parseParts(a);
  final List<int> pb = _parseParts(b);
  final int len = pa.length > pb.length ? pa.length : pb.length;
  for (int i = 0; i < len; i++) {
    final int va = i < pa.length ? pa[i] : 0;
    final int vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

List<int> _parseParts(String version) =>
    normalizeVersion(version)
        .split('.')
        .map((String part) => int.tryParse(part) ?? 0)
        .toList(growable: false);
