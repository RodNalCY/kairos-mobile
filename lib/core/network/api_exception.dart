import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  String? firstErrorFor(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) {
      return null;
    }
    return errors.first;
  }

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      final parsedErrors = <String, List<String>>{};
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          final value = entry.value;
          if (value is List) {
            parsedErrors[key] = value.map((e) => e.toString()).toList();
          } else if (value != null) {
            parsedErrors[key] = [value.toString()];
          }
        }
      }

      String? serverMessage = data['message']?.toString();
      if (parsedErrors.isNotEmpty) {
        final firstFieldList = parsedErrors.values.first;
        if (firstFieldList.isNotEmpty) {
          serverMessage = firstFieldList.first;
        }
      }

      return ApiException(
        message: serverMessage ?? 'No se pudo procesar la solicitud.',
        statusCode: statusCode,
        fieldErrors: parsedErrors,
      );
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const ApiException(
        message: 'La conexión tardó demasiado. Verifica tu red e inténtalo de nuevo.',
      ),
      DioExceptionType.connectionError => const ApiException(
        message: 'No se pudo conectar con el servidor de Kairos.',
      ),
      _ => ApiException(
        message: 'Ocurrió un error inesperado de comunicación.',
        statusCode: statusCode,
      ),
    };
  }

  @override
  String toString() => message;
}
