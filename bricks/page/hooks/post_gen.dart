import 'dart:io';

import 'package:mason/mason.dart';

/// Formats the page, which also removes blank lines left by template tags.
Future<void> run(HookContext context) async {
  final page = '${context.vars['name']}'.snakeCase;
  await Process.run(
    'dart',
    ['format', page],
    runInShell: Platform.isWindows,
  );
}
