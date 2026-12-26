import 'package:flutter/foundation.dart';

/// Backend configuration for Node.js Express + Firebase Firestore API.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kIsWeb ? 'http://localhost:4000' : 'http://localhost:4000',
  );

  static const Duration requestTimeout = Duration(seconds: 6);
}
