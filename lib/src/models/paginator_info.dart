/// Pagination information returned from list queries.
class PaginatorInfo {
  final int total;
  final int count;
  final int perPage;
  final int currentPage;
  final int lastPage;
  final bool hasMorePages;
  final int? firstItem;
  final int? lastItem;

  PaginatorInfo({
    required this.total,
    required this.count,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
    required this.hasMorePages,
    this.firstItem,
    this.lastItem,
  });

  factory PaginatorInfo.fromJson(Map<String, dynamic> json) {
    return PaginatorInfo(
      total: json['total'] as int? ?? 0,
      count: json['count'] as int? ?? 0,
      perPage: json['perPage'] as int? ?? 20,
      currentPage: json['currentPage'] as int? ?? 1,
      lastPage: json['lastPage'] as int? ?? 1,
      hasMorePages: json['hasMorePages'] as bool? ?? false,
      firstItem: json['firstItem'] as int?,
      lastItem: json['lastItem'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'count': count,
        'perPage': perPage,
        'currentPage': currentPage,
        'lastPage': lastPage,
        'hasMorePages': hasMorePages,
        'firstItem': firstItem,
        'lastItem': lastItem,
      };
}

/// Paginated result wrapper.
class PaginatedResult<T> {
  final List<T> data;
  final PaginatorInfo paginatorInfo;

  PaginatedResult({
    required this.data,
    required this.paginatorInfo,
  });
}
