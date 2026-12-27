import 'dart:io';

import 'package:mason/mason.dart';

/// Finds the package path of the output folder, used by the import.
void run(HookContext context) {
  final output = Directory.current.absolute;
  final root = _findRoot(output);
  // Outside of lib, files cannot be imported with a package path.
  var folder = './';
  if (root != null) {
    final package = RegExp(r'^name:\s*(\w+)', multiLine: true)
        .firstMatch(
            File.fromUri(root.uri.resolve('pubspec.yaml')).readAsStringSync())
        ?.group(1);
    final segments = output.path
        .substring(root.path.length)
        .split(Platform.pathSeparator)
      ..removeWhere((segment) => segment.isEmpty);
    if (package != null && segments.firstOrNull == 'lib') {
      folder = ['package:$package', ...segments.skip(1), ''].join('/');
    }
  }
  context.vars = {...context.vars, 'folder': folder};
}

/// The closest folder with a pubspec.yaml.
Directory? _findRoot(Directory directory) {
  if (File.fromUri(directory.uri.resolve('pubspec.yaml')).existsSync()) {
    return directory;
  }
  final parent = directory.parent;
  return parent.path == directory.path ? null : _findRoot(parent);
}
