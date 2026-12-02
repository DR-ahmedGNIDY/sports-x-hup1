import 'error_text.dart';

/// Thrown by repositories when a backend call fails.
///
/// [rawMessage] is what the server (or the network layer) said, in English.
/// [message] is what the UI shows: the same text in the app's current
/// language — see error_text.dart for why the translation lives here rather
/// than on the server.
class AppException implements Exception {
  const AppException(this.rawMessage, {this.statusCode});

  final String rawMessage;
  final int? statusCode;

  String get message => localizeError(rawMessage, statusCode);

  @override
  String toString() => message;
}
