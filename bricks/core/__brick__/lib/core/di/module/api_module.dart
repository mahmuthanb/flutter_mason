import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:{{name.snakeCase()}}/core/interceptor/error_interceptor.dart';
import 'package:{{name.snakeCase()}}/core/interceptor/log_interceptor.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/data/service/app_service.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/data/service/mock_app_service.dart';
import 'package:{{name.snakeCase()}}/core/config/app_config.dart';
import 'package:{{name.snakeCase()}}/core/di/locator.dart';

@module
abstract class ApiModule {
  @LazySingleton(order: -998)
  Dio get injectRetrofitAPI {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: getIt<AppConfig>().baseUrl,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "accept": "*/*",
        },
        connectTimeout: const Duration(minutes: 1),
        receiveTimeout: const Duration(minutes: 1),
        sendTimeout: const Duration(minutes: 1),
      ),
    );

    // dio.interceptors.add(CertificatePinningInterceptor2(
    //     allowedSHAFingerprints: [
    //       getIt<AppConfig>().certificateFingerprintSHA256
    //     ]));

    dio.interceptors.add(ErrorInterceptor());
    if (kDebugMode) {
      dio.interceptors.add(LoggerInterceptor());
    }
    return dio;
  }

  @Environment(Environment.prod)
  @lazySingleton
  AppService get appService => AppService(injectRetrofitAPI);

  @Environment(Environment.dev)
  @Environment(Environment.test)
  @lazySingleton
  AppService get appServiceMock => MockAppService();
}
