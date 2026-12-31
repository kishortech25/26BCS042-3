/// Lightweight pagination and thumbnail hints to keep the app responsive
/// on lower-memory Android devices as shelter records grow.
///
/// Performance helpers MUST NEVER bypass access controls or expose private fields.
class QueryPaginationHelper {
  const QueryPaginationHelper._();

  /// Recommended thumbnail decode bounds for lower-memory Android devices.
  static const int thumbnailMaxWidth = 256;
  static const int thumbnailMaxHeight = 256;

  /// Default page size for animal, medical, volunteer shift, and donation lists.
  static const int defaultPageSize = 20;

  /// Returns a safe slice of [items] for the given 0-indexed [page].
  static List<T> paginate<T>(
    List<T> items, {
    required int page,
    int pageSize = defaultPageSize,
  }) {
    if (items.isEmpty || page < 0 || pageSize <= 0) return const [];
    final start = page * pageSize;
    if (start >= items.length) return const [];
    final end = (start + pageSize).clamp(0, items.length);
    return items.sublist(start, end);
  }

  /// Total number of pages for [itemCount] records.
  static int pageCount(int itemCount, {int pageSize = defaultPageSize}) {
    if (itemCount <= 0 || pageSize <= 0) return 0;
    return (itemCount + pageSize - 1) ~/ pageSize;
  }
}
