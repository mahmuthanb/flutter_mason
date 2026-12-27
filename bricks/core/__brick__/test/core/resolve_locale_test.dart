import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';

void main() {
  const supported = [Locale('en'), Locale('tr')];

  test('matches by language', () {
    expect(const Locale('tr', 'TR').resolveIn(supported), const Locale('tr'));
  });

  test('falls back to the first supported locale', () {
    const Locale? unknown = null;
    expect(const Locale('de').resolveIn(supported), const Locale('en'));
    expect(unknown.resolveIn(supported), const Locale('en'));
  });
}
