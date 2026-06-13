import '../network/api_exception.dart';

/// Short, user-facing message for error UI (no stack traces).
String userFacingError(Object error) {
  if (error is ApiException) {
    if (error.statusCode == 401) return 'Please sign in again.';
    if (error.statusCode == 404) return 'Not found.';
    if (error.message.isNotEmpty) return error.message;
  }
  final text = error.toString();
  if (text.contains('SocketException') ||
      text.contains('Connection refused') ||
      text.contains('Failed host lookup') ||
      text.contains('Network is unreachable')) {
    return 'No connection to the server. Try Demo mode from the welcome screen, or check your network.';
  }
  if (text.contains('TimeoutException') || text.contains('timed out')) {
    return 'Request timed out. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}
