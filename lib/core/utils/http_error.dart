import 'dart:convert';

import 'package:http/http.dart' as http;

String httpErrorMessage(http.Response response, String action) {
  final detail = readApiError(response.body);
  if (detail == null) {
    return '$action (HTTP ${response.statusCode})';
  }
  return '$action (HTTP ${response.statusCode}): $detail';
}

String? readApiError(String body) {
  final trimmed = body.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  try {
    final decoded = json.decode(trimmed);
    if (decoded is Map && decoded['error'] != null) {
      final message = decoded['error'].toString().trim();
      if (message.isNotEmpty) {
        return message;
      }
    }
  } catch (_) {}
  if (trimmed.length > 280) {
    return '${trimmed.substring(0, 280)}...';
  }
  return trimmed;
}
