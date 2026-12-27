import 'dart:io';
import 'package:dio/dio.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/app_localizations.dart';

/// Replaces dio errors with exceptions that have a translated message.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) =>
      handler.next(_map(err));

  DioException _map(DioException err) => switch (err.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.transformTimeout =>
          DeadlineExceededException(err),
        DioExceptionType.badCertificate => SSLCertificateException(err),
        DioExceptionType.connectionError => ConnectionException(err),
        DioExceptionType.cancel => CancelException(err),
        DioExceptionType.badResponse => switch (err.response?.statusCode) {
            400 => BadRequestException(err),
            401 => UnauthorizedException(err),
            404 => NotFoundException(err),
            409 => ConflictException(err),
            500 || 504 => InternalServerErrorException(err),
            final code => BaseError('HTTP status $code', (l) => l.errorUnknown, err),
          },
        DioExceptionType.unknown => switch (err.error) {
            SocketException() => BaseError('Socket error', (l) => l.errorConnection, err),
            FormatException() => BaseError('Format error', (l) => l.errorUnknown, err),
            // HandshakeException is a TlsException, so it must come first.
            HandshakeException() => BaseError('TLS handshake error', (l) => l.errorCertificate, err),
            TlsException() => BaseError('TLS error', (l) => l.errorCertificate, err),
            HttpException() => BaseError('HTTP error', (l) => l.errorConnection, err),
            _ => BaseError('Unknown error', (l) => l.errorUnknown, err),
          },
      };
}

/// Keeps the details (response, type, cause) of the original [DioException].
class BaseError extends DioException {
  BaseError(this.text, this.localized, DioException source)
      : super(
          requestOptions: source.requestOptions,
          response: source.response,
          type: source.type,
          error: source.error,
          stackTrace: source.stackTrace,
          message: source.message,
        );

  /// For logs. Show [localized] to the user.
  final String text;
  final String Function(AppLocalizations l10n) localized;

  @override
  String toString() => text;
}

class ConnectionException extends BaseError {
  ConnectionException(DioException source)
      : super('Connection error', (l) => l.errorConnection, source);
}

class BadRequestException extends BaseError {
  BadRequestException(DioException source)
      : super('Invalid request', (l) => l.errorBadRequest, source);
}

class InternalServerErrorException extends BaseError {
  InternalServerErrorException(DioException source)
      : super('Server error', (l) => l.errorUnknown, source);
}

class ConflictException extends BaseError {
  ConflictException(DioException source)
      : super('Conflict', (l) => l.errorConflict, source);
}

class UnauthorizedException extends BaseError {
  UnauthorizedException(DioException source)
      : super('Access denied', (l) => l.errorUnauthorized, source);
}

class NotFoundException extends BaseError {
  NotFoundException(DioException source)
      : super('Not found', (l) => l.errorNotFound, source);
}

class NoInternetConnectionException extends BaseError {
  NoInternetConnectionException(DioException source)
      : super('No internet connection', (l) => l.noConnectionMessage, source);
}

class DeadlineExceededException extends BaseError {
  DeadlineExceededException(DioException source)
      : super('Connection timed out', (l) => l.errorTimeout, source);
}

class CancelException extends BaseError {
  CancelException(DioException source)
      : super('Request cancelled', (l) => l.errorCancelled, source);
}

class SSLCertificateException extends BaseError {
  SSLCertificateException(DioException source)
      : super('Certificate could not be verified', (l) => l.errorCertificate, source);
}
