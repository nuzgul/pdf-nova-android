/// Parses user page ranges like "1-3, 5, 8-12" (1-based, inclusive) against [pageCount].
/// Returns groups in the order written; throws [FormatException] with a user-safe reason.
List<List<int>> parsePageRanges(String input, int pageCount) {
  final text = input.replaceAll(' ', '');
  if (text.isEmpty) throw const FormatException('empty');
  final groups = <List<int>>[];
  for (final part in text.split(',')) {
    if (part.isEmpty) throw const FormatException('syntax');
    final m = RegExp(r'^(\d+)(?:-(\d+))?$').firstMatch(part);
    if (m == null) throw FormatException('syntax', part);
    final a = int.parse(m.group(1)!);
    final b = m.group(2) == null ? a : int.parse(m.group(2)!);
    if (a < 1 || b < 1 || a > pageCount || b > pageCount) throw FormatException('out_of_range', part);
    if (b < a) throw FormatException('reversed', part);
    groups.add([for (var i = a; i <= b; i++) i]);
  }
  return groups;
}

/// Flattened, de-duplicated pages preserving first occurrence order.
List<int> parsePageSelection(String input, int pageCount) {
  final seen = <int>{};
  return [for (final g in parsePageRanges(input, pageCount)) ...g].where(seen.add).toList();
}

/// [1..n] split into chunks of [every] pages.
List<List<int>> chunkPages(int pageCount, int every) {
  if (every < 1) throw const FormatException('every');
  return [
    for (var s = 1; s <= pageCount; s += every) [for (var i = s; i < s + every && i <= pageCount; i++) i],
  ];
}

/// Compact display: [1,2,3,5,8,9] -> "1-3, 5, 8-9".
String formatPageList(List<int> pages) {
  if (pages.isEmpty) return '';
  final sorted = [...pages]..sort();
  final out = <String>[];
  var start = sorted.first;
  var prev = start;
  for (final p in sorted.skip(1)) {
    if (p == prev + 1) {
      prev = p;
      continue;
    }
    out.add(start == prev ? '$start' : '$start-$prev');
    start = prev = p;
  }
  out.add(start == prev ? '$start' : '$start-$prev');
  return out.join(', ');
}
