import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{name.snakeCase()}}/core/source/app_storage.dart';
import 'package:{{name.snakeCase()}}/core/source/local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<LocalDataSource> open() async =>
      LocalDataSourceImpl(await AppStorage.create(const FlutterSecureStorage()));

  test('values survive a restart', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final source = await open();
    expect(source.locale, isNull);
    expect(source.appearance, ThemeMode.system);

    await source.setLocale(const Locale('tr', 'TR'));
    await source.setAppearance(ThemeMode.dark);

    final reopened = await open();
    expect(reopened.locale, const Locale('tr'));
    expect(reopened.appearance, ThemeMode.dark);
  });

  test('writing null removes the value', () async {
    FlutterSecureStorage.setMockInitialValues({'email': 'user@example.com'});
    final source = await open();
    expect(source.email, 'user@example.com');

    await source.setEmail(null);

    expect((await open()).email, isNull);
  });

  test('clear removes every value', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final source = await open();
    await source.setEmail('user@example.com');
    await source.setLocale(const Locale('tr'));
    await source.setAppearance(ThemeMode.dark);

    await source.clear();

    for (final current in [source, await open()]) {
      expect(current.email, isNull);
      expect(current.locale, isNull);
      expect(current.appearance, ThemeMode.system);
    }
  });
}
