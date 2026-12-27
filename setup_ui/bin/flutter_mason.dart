import 'dart:io';
import 'dart:isolate';

import 'package:flutter_mason/setup_server.dart';

Future<void> main(List<String> arguments) async {
  // The package lives next to the bricks, both in a clone and in the pub cache.
  final library = await Isolate.resolvePackageUri(
    Uri.parse('package:flutter_mason/setup_server.dart'),
  );
  final server = await SetupServer.start(
    brick: Directory.fromUri(library!.resolve('../../bricks/core/')),
    page: File.fromUri(library.resolve('setup.html')),
  );
  print('Setup screen: ${server.url}');
  print('Press Ctrl+C to stop.');
  if (!arguments.contains('--no-open')) await _open('${server.url}');
}

Future<void> _open(String url) async {
  final (command, arguments) = switch (Platform.operatingSystem) {
    'macos' => ('open', [url]),
    'windows' => ('rundll32', ['url.dll,FileProtocolHandler', url]),
    _ => ('xdg-open', [url]),
  };
  try {
    await Process.run(command, arguments);
  } on ProcessException {
    // The address is already printed, so it can be opened by hand.
  }
}
