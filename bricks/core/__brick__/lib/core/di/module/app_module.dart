import 'package:injectable/injectable.dart';
import 'package:{{name.snakeCase()}}/core/source/app_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

@module
abstract class AppModule {
  @Environment(Environment.dev)
  @Environment(Environment.prod)
  @preResolve
  Future<AppStorage> get appStorage =>
      AppStorage.create(const FlutterSecureStorage());

  @Environment(Environment.dev)
  @Environment(Environment.prod)
  @preResolve
  Future<PackageInfo> get info => PackageInfo.fromPlatform();

  @Environment(Environment.dev)
  @Environment(Environment.prod)
  Connectivity get connectivity => Connectivity();
}
