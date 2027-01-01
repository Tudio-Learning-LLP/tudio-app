/// Compares two semantic version strings (`major.minor.patch`).
/// Returns `< 0` if `a < b`, `0` if equal, `> 0` if `a > b`.
/// Non-numeric build/prerelease suffixes are ignored safely.
int compareSemanticVersions(String a, String b) {
  final pa = _parseParts(a);
  final pb = _parseParts(b);
  for (var i = 0; i < 3; i++) {
    final diff = pa[i] - pb[i];
    if (diff != 0) return diff;
  }
  return 0;
}

bool isVersionBelow(String current, String minSupported) =>
    compareSemanticVersions(current, minSupported) < 0;

List<int> _parseParts(String raw) {
  final core = raw.trim().split('+').first.split('-').first;
  final segs = core.split('.');
  return List<int>.generate(3, (i) {
    if (i >= segs.length) return 0;
    return int.tryParse(segs[i].trim()) ?? 0;
  }, growable: false);
}
