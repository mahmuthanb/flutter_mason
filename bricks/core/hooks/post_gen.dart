import 'dart:io';

import 'package:mason/mason.dart';

/// Turns the generated files into an app that is ready to run.
Future<void> run(HookContext context) async {
  final vars = context.vars;
  final languages = (vars['languages'] as List).cast<String>();
  final platforms = (vars['platforms'] as List).cast<String>();

  _removeUnusedTranslations(languages);
  if (vars['is_change_notifier'] != true) _removeChangeNotifierFiles();

  final steps = <(String, List<String>)>[
    (
      'Creating platform folders',
      [
        'flutter', 'create', '.', //
        '--project-name', (vars['name'] as String).snakeCase,
        '--org', vars['org'] as String,
        '--description', vars['description'] as String,
        '--platforms', platforms.join(','),
      ],
    ),
    ('Installing packages', ['flutter', 'pub', 'get']),
    ('Generating translations', ['flutter', 'gen-l10n']),
    ('Generating code', ['dart', 'run', 'build_runner', 'build']),
    // Also removes the blank lines left by template tags.
    ('Formatting code', ['dart', 'format', 'lib', 'test']),
  ];

  for (final (index, (label, command)) in steps.indexed) {
    final progress = context.logger.progress(label);
    final error = await _run(command);
    if (error != null) {
      progress.fail();
      context.logger
        ..err(error)
        ..info('Fix the problem, then run these in the project folder:');
      for (final (_, remaining) in steps.skip(index)) {
        context.logger.info('  ${remaining.map(_quote).join(' ')}');
      }
      exit(ExitCode.software.code);
    }
    progress.complete();
  }

  if (platforms.contains('ios')) _declareIosLanguages(languages);

  context.logger.success(
    'Ready. Start with: flutter run -t lib/main_development.dart',
  );
}

/// Returns the output when the command fails, null when it succeeds.
Future<String?> _run(List<String> command) async {
  try {
    final result = await Process.run(
      command.first,
      command.skip(1).toList(),
      // flutter and dart are .bat files on Windows.
      runInShell: Platform.isWindows,
    );
    return result.exitCode == 0 ? null : '${result.stdout}\n${result.stderr}';
  } on ProcessException catch (error) {
    return error.toString();
  }
}

String _quote(String argument) =>
    argument.isEmpty || argument.contains(RegExp(r'[^\w./,-]'))
        ? "'${argument.replaceAll("'", r"'\''")}'"
        : argument;

void _removeUnusedTranslations(List<String> languages) {
  final used = {for (final language in languages) 'app_$language.arb'};
  for (final file in Directory('assets/arb').listSync().whereType<File>()) {
    if (!used.contains(file.uri.pathSegments.last)) file.deleteSync();
  }
}

void _removeChangeNotifierFiles() {
  Directory('lib/core/base').deleteSync(recursive: true);
  for (final page in ['home', 'root']) {
    File('lib/application/feature/$page/${page}_vm.dart').deleteSync();
  }
}

/// iOS only offers the languages listed in Info.plist.
void _declareIosLanguages(List<String> languages) {
  final plist = File('ios/Runner/Info.plist');
  final content = plist.readAsStringSync();
  final end = content.lastIndexOf('</dict>');
  if (end == -1 || content.contains('CFBundleLocalizations')) return;
  final entries = languages.map((l) => '\t\t<string>$l</string>\n').join();
  plist.writeAsStringSync(
    '${content.substring(0, end)}'
    '\t<key>CFBundleLocalizations</key>\n\t<array>\n$entries\t</array>\n'
    '${content.substring(end)}',
  );
}
