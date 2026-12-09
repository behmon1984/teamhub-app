/// Cursor pagination per the contract: list endpoints return
/// `{items: [...], next_cursor: string|null}` and accept `cursor` + `limit`.
library;

/// One page of a cursor-paginated list.
class CursorPage<T> {
  const CursorPage({required this.items, required this.nextCursor});

  /// Parses `{items, next_cursor}` with [fromJson] applied to every item.
  factory CursorPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = json['items'];
    return CursorPage(
      items: [
        for (final e in raw is List ? raw : const <Object?>[])
          fromJson(e as Map<String, dynamic>),
      ],
      nextCursor: json['next_cursor'] as String?,
    );
  }

  final List<T> items;

  /// Opaque cursor of the next page; null on the last page.
  final String? nextCursor;

  bool get hasMore => nextCursor != null;
}

/// Fetches one page; the cursor is null for the first page.
typedef PageFetcher<T> = Future<CursorPage<T>> Function(String? cursor);

/// Follows `next_cursor` until the list ends and returns every item.
/// [maxPages] guards against a server that never terminates.
Future<List<T>> fetchAllPages<T>(
  PageFetcher<T> fetchPage, {
  int maxPages = 100,
}) async {
  final all = <T>[];
  String? cursor;
  for (var i = 0; i < maxPages; i++) {
    final page = await fetchPage(cursor);
    all.addAll(page.items);
    cursor = page.nextCursor;
    if (cursor == null) break;
  }
  return all;
}
