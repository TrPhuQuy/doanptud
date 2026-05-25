
/// Custom exception types for the application
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.'])
      : super(statusCode: 401);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Không tìm thấy dữ liệu.'])
      : super(statusCode: 404);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Lỗi server. Vui lòng thử lại sau.'])
      : super(statusCode: 500);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Không có kết nối mạng.']);
}

class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;
  const ValidationException(super.message, {this.fieldErrors})
      : super(statusCode: 400);
}

/// Sealed result type for handling success/failure
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Result<T> {
  final AppException error;
  const Failure(this.error);
}

extension ResultExtension<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
  T? get data => isSuccess ? (this as Success<T>).data : null;
  AppException? get error => isFailure ? (this as Failure<T>).error : null;
}
