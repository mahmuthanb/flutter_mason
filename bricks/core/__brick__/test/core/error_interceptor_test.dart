import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{name.snakeCase()}}/core/interceptor/error_interceptor.dart';

typedef _Respond = ResponseBody Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);
  final _Respond respond;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
          Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      respond(options);

  @override
  void close({bool force = false}) {}
}

Future<DioException> _errorOf(_Respond respond) async {
  final dio = Dio()
    ..httpClientAdapter = _FakeAdapter(respond)
    ..interceptors.add(ErrorInterceptor());
  try {
    await dio.get<dynamic>('https://example.com');
  } on DioException catch (error) {
    return error;
  }
  fail('The request should have failed');
}

void main() {
  for (final type in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.transformTimeout,
  ]) {
    test('maps $type to DeadlineExceededException', () async {
      final error = await _errorOf(
          (options) => throw DioException(requestOptions: options, type: type));
      expect(error, isA<DeadlineExceededException>());
    });
  }

  test('keeps the server response', () async {
    final error = await _errorOf((_) => ResponseBody.fromString('body', 401));
    expect(error, isA<UnauthorizedException>());
    expect(error.response?.data, 'body');
  });

  test('gives other status codes a translated message', () async {
    final error = await _errorOf((_) => ResponseBody.fromString('body', 503));
    expect(error, isA<BaseError>());
    expect(error.response?.statusCode, 503);
  });

  test('maps unknown errors by their cause', () async {
    final error = await _errorOf((_) => throw const HandshakeException());
    expect(error, isA<BaseError>());
    expect(error.error, isA<HandshakeException>());
    expect(error.toString(), 'TLS handshake error');
  });
}
