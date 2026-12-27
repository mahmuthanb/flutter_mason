import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Replaces platform plugins, which are not available in tests.
@module
abstract class TestModule {
  @Environment(Environment.test)
  PackageInfo get info => PackageInfo(
        appName: 'Test',
        packageName: 'com.example.test',
        version: '1.0.0',
        buildNumber: '1',
      );

  @Environment(Environment.test)
  Connectivity get connectivity => _OnlineConnectivity();
}

class _OnlineConnectivity implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async =>
      [ConnectivityResult.wifi];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      Stream.value([ConnectivityResult.wifi]);
}
