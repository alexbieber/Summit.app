/// Extracts human-readable messages from Summit API error payloads.
abstract final class ApiErrorParser {
  static String messageFrom(dynamic data) {
    if (data is! Map) return '';

    final topLevel = data['message'];
    if (topLevel is String && topLevel.trim().isNotEmpty) {
      return topLevel.trim();
    }

    final error = data['error'];
    if (error is Map) {
      final nested = error['message'];
      if (nested is String && nested.trim().isNotEmpty) {
        return nested.trim();
      }
      final details = error['details'];
      if (details is List && details.isNotEmpty) {
        return details
            .map((item) {
              if (item is Map) {
                final field = item['field'] ?? item['path'];
                final msg = item['message'];
                if (field != null && msg != null) return '$field: $msg';
                if (msg != null) return msg.toString();
              }
              return item.toString();
            })
            .join('\n');
      }
    }

    if (error is String && error.trim().isNotEmpty) {
      return error.trim();
    }

    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      return errors.map((e) => e.toString()).join('\n');
    }

    return '';
  }
}
