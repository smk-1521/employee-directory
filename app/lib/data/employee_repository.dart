import 'package:dio/dio.dart';

import '../core/config.dart';
import 'employee.dart';

/// A failure the UI can show as-is.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What the provider depends on. Tests pass a fake.
abstract class EmployeeRepository {
  Future<EmployeeList> fetchEmployees();
}

/// Calls the Laravel backend with Dio.
class ApiEmployeeRepository implements EmployeeRepository {
  ApiEmployeeRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 60),
              headers: {'Accept': 'application/json'},
            ),
          );

  final Dio _dio;

  @override
  Future<EmployeeList> fetchEmployees() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/employees');
      final body = response.data;
      if (body == null) {
        throw const ApiException('The server sent an empty response.');
      }
      return EmployeeList.fromJson(body);
    } on DioException catch (error) {
      throw _friendly(error);
    }
  }

  ApiException _friendly(DioException error) {
    final type = error.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.sendTimeout) {
      return const ApiException('The server took too long to respond.');
    }
    if (type == DioExceptionType.connectionError) {
      return const ApiException(
        'Could not reach the server. Check that the backend is running.',
      );
    }
    final body = error.response?.data;
    if (body is Map && body['message'] is String) {
      return ApiException(body['message'] as String);
    }
    final status = error.response?.statusCode;
    return ApiException(
      status == null ? 'Something went wrong.' : 'Server error ($status).',
    );
  }
}
