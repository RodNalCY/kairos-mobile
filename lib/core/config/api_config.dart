import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  /// Normaliza cualquier URL multimedia devuelta por el backend para que
  /// coincida con el host/puerto alcanzable desde el dispositivo o emulador
  /// (por ejemplo, convirtiendo `localhost:8000` -> `10.0.2.2:8000` en Android).
  static String? resolveMediaUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    final apiUri = Uri.tryParse(baseUrl);
    if (apiUri == null) {
      return trimmed;
    }

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null) {
      return trimmed;
    }

    // Si es una ruta relativa (ej. "/storage/avatars/abc.jpg" o "avatars/abc.jpg")
    if (!parsed.hasScheme) {
      final cleanPath = trimmed.startsWith('/') ? trimmed : '/storage/$trimmed';
      return Uri(
        scheme: apiUri.scheme,
        host: apiUri.host,
        port: apiUri.hasPort ? apiUri.port : null,
        path: cleanPath,
      ).toString();
    }

    // Si viene con localhost o 127.0.0.1 pero nuestro API usa otro host (ej. 10.0.2.2 o IP LAN)
    const loopbackHosts = {'localhost', '127.0.0.1', '0.0.0.0'};
    if (loopbackHosts.contains(parsed.host.toLowerCase()) &&
        apiUri.host.isNotEmpty &&
        parsed.host.toLowerCase() != apiUri.host.toLowerCase()) {
      return parsed
          .replace(
            scheme: apiUri.scheme,
            host: apiUri.host,
            port: apiUri.hasPort ? apiUri.port : parsed.port,
          )
          .toString();
    }

    return trimmed;
  }

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
