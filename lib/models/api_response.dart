class ApiResponse<T> {
  final int code;
  final String message;
  final T? data;
  final int? total;
  final int? page;
  final int? pageSize;

  ApiResponse({
    required this.code,
    required this.message,
    this.data,
    this.total,
    this.page,
    this.pageSize,
  });

  bool get isSuccess => code == 0;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJson,
  ) {
    return ApiResponse<T>(
      code: json['code'] ?? -1,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJson != null
          ? fromJson(json['data'])
          : (json['data'] == null ? null : json['data'] as T?),
      total: json['total'],
      page: json['page'],
      pageSize: json['page_size'] ?? json['pageSize'],
    );
  }
}
