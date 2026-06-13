import 'api_error_parser.dart';

class ApiResponse<T> {
  const ApiResponse({required this.success, this.data, this.message});

  final bool success;
  final T? data;
  final String? message;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic raw) parseData,
  ) {
    final parsedMessage = ApiErrorParser.messageFrom(json);
    return ApiResponse(
      success: json['success'] == true,
      data: json['data'] != null ? parseData(json['data']) : null,
      message: json['message'] as String? ?? (parsedMessage.isEmpty ? null : parsedMessage),
    );
  }
}
