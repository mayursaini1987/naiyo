import 'package:flutter/foundation.dart';
import 'package:naiyo/core/errors/failures.dart';

/// Prints a structured authentication log entry to the console.
void logAuth(String scope, String message) {
  debugPrint('[Auth][$scope] $message');
}

/// Formats a [Failure] for console logging without exposing sensitive fields.
String formatFailureForLog(Failure failure) {
  final codePart = failure.code != null ? ', code=${failure.code}' : '';
  return 'type=${failure.runtimeType}$codePart, message=${failure.message}';
}
