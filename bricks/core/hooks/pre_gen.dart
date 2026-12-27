import 'dart:convert';
import 'dart:io';

import 'package:mason/mason.dart';

/// Validates the answers and prepares the values used by the templates.
void run(HookContext context) {
  // Answers such as "123456" arrive as numbers, so everything is stringified.
  String read(String key) => '${context.vars[key] ?? ''}'.trim();
  List<String> readList(String key) =>
      [for (final item in context.vars[key] as List? ?? []) '$item'];

  final name = read('name');
  final org = read('org');
  final color = read('primary_color').replaceFirst('#', '').toUpperCase();
  final font = read('font');
  final stateManagement = read('state_management');
  final platforms = readList('platforms');
  final languages = readList('languages')..sort();

  final errors = [
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name.snakeCase))
      'name: "$name" must start with a letter and use only English letters, '
          'digits and spaces.',
    if (!RegExp(r'^[a-zA-Z]\w*(\.[a-zA-Z]\w*)+$').hasMatch(org))
      'org: "$org" must look like com.example.',
    if (!RegExp(r'^[0-9A-F]{6}$').hasMatch(color))
      'primary_color: "${read('primary_color')}" must look like #4B87B9.',
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9 ]*$').hasMatch(font))
      'font: "$font" must be a Google Fonts name, such as Open Sans.',
    for (final (key, values, allowed) in [
      (
        'state_management',
        [stateManagement],
        ['change_notifier', 'riverpod', 'bloc'],
      ),
      ('platforms', platforms, ['android', 'ios']),
      ('languages', languages, ['en', 'tr']),
    ])
      if (values.isEmpty || !values.every(allowed.contains))
        '$key: choose at least one of ${allowed.join(', ')}.',
  ];
  if (errors.isNotEmpty) {
    errors.forEach(context.logger.err);
    exit(ExitCode.usage.code);
  }

  context.vars = {
    ...context.vars,
    'name': name,
    'org': org,
    'description': read('description'),
    // A JSON string is also a valid, safely quoted YAML string.
    'description_yaml': jsonEncode(read('description')),
    'primary_color': color,
    'font': font,
    'is_change_notifier': stateManagement == 'change_notifier',
    'is_riverpod': stateManagement == 'riverpod',
    'is_bloc': stateManagement == 'bloc',
    // A change notifier holds its own state, the others expose a state object.
    'state': stateManagement == 'change_notifier' ? 'viewModel' : 'state',
    'app_state':
        stateManagement == 'change_notifier' ? 'appViewModel' : 'appState',
    'platforms': platforms,
    'languages': languages,
    'default_language': languages.first,
    'is_multilingual': languages.length > 1,
    'has_android': platforms.contains('android'),
    'has_ios': platforms.contains('ios'),
  };
}
