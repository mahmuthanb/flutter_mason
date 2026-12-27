import 'dart:async';
import 'dart:developer';

import 'package:{{name.snakeCase()}}/core/di/locator.dart';
import 'package:{{name.snakeCase()}}/core/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}
Future<void> bootstrap(FutureOr<Widget> Function() builder, String env) async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      log(details.exceptionAsString(), stackTrace: details.stack);
      FlutterError.dumpErrorToConsole(details);
    };
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge,
        overlays: [SystemUiOverlay.bottom]);
    await setupDI(env);
{{#is_riverpod}}
    runApp(ProviderScope(child: await builder()));
{{/is_riverpod}}
{{^is_riverpod}}
    runApp(await builder());
{{/is_riverpod}}
  }, (error, stackTrace) {
    Log.e(error.toString(), tag: "Zone Error");
    Log.e(stackTrace.toString(), tag: "Zone StackTrace");
  });
}
