import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../errors/app_exceptions.dart';

/// Dio HTTP client configured with JWT interceptor and error handling
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: kApiUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(),
      _ErrorInterceptor(),
    ]);
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    final response = await _dio.get(path, queryParameters: queryParameters);
    return fromJson(response.data['data']);
  }

  Future<T> post<T>(
    String path, {
    required Map<String, dynamic> data,
    required T Function(dynamic) fromJson,
  }) async {
    final response = await _dio.post(path, data: data);
    return fromJson(response.data['data']);
  }

  Future<T> put<T>(
    String path, {
    required Map<String, dynamic> data,
    required T Function(dynamic) fromJson,
  }) async {
    final response = await _dio.put(path, data: data);
    return fromJson(response.data['data']);
  }

  Future<bool> delete(String path) async {
    final response = await _dio.delete(path);
    return response.data['success'] == true;
  }

  /// Raw response for paginated or custom responses
  Future<Response> rawGet(String path,
      {Map<String, dynamic>? queryParameters}) =>
      _dio.get(path, queryParameters: queryParameters);
}

/// Attaches Bearer token to every request
class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(kTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Translates HTTP errors to typed AppExceptions
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.connectionError:
        throw const NetworkException();
      default:
        final statusCode = err.response?.statusCode;
        final message = _extractMessage(err.response?.data) ?? err.message ?? 'Lỗi không xác định';
        throw switch (statusCode) {
          401 => UnauthorizedException(message),
          404 => NotFoundException(message),
          400 => ValidationException(message),
          500 => ServerException(message),
          _ => AppException(message, statusCode: statusCode),
        };
    }
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String?;
    }
    return null;
  }
}
