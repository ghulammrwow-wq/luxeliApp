class BaseResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;

  BaseResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
  });

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return BaseResponse<T>(
      success: json['success'] as bool,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
      message: json['message'] as String?,
      statusCode: json['statusCode'] as int?,
    );
  }
}

