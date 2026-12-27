import 'dart:io';

import 'package:mason/mason.dart';

/// Detects the package and state management of the app from its pubspec.yaml.
void run(HookContext context) {
  final output = Directory.current.absolute;
  final root = _findRoot(output);
  final pubspec = root == null
      ? ''
      : File.fromUri(root.uri.resolve('pubspec.yaml')).readAsStringSync();
  bool uses(String package) => pubspec.contains(
        RegExp('^\\s+$package:', multiLine: true),
      );

  final isRiverpod = uses('flutter_riverpod');
  final isBloc = !isRiverpod && uses('flutter_bloc');
  final package =
      RegExp(r'^name:\s*(\w+)', multiLine: true).firstMatch(pubspec)?.group(1);
  final path = root == null ? '' : output.path.substring(root.path.length);
  final segments = path.split(Platform.pathSeparator)
    ..removeWhere((segment) => segment.isEmpty);
  final inLib = package != null && segments.firstOrNull == 'lib';
  final page = '${context.vars['name']}'.snakeCase;
  context.vars = {
    ...context.vars,
    'is_riverpod': isRiverpod,
    'is_bloc': isBloc,
    'is_change_notifier': !isRiverpod && !isBloc,
    // Outside of lib, files cannot be imported with a package path.
    'lib': package == null ? '' : 'package:$package',
    'folder': inLib
        ? ['package:$package', ...segments.skip(1), page, ''].join('/')
        : './',
  };
}

/// The closest folder with a pubspec.yaml.
Directory? _findRoot(Directory directory) {
  if (File.fromUri(directory.uri.resolve('pubspec.yaml')).existsSync()) {
    return directory;
  }
  final parent = directory.parent;
  return parent.path == directory.path ? null : _findRoot(parent);
}
