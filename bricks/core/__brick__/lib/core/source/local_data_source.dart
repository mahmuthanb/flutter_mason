import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/core/source/app_storage.dart';
import 'package:injectable/injectable.dart';

abstract class LocalDataSource {
  /// Null until a language is stored.
  Locale? get locale;
  Future setLocale(Locale locale);

  ThemeMode get appearance;
  Future setAppearance(ThemeMode themeMode);

  /// Removes every stored value, including the language and the theme.
  Future<void> clear();

  String? get email;
  Future setEmail(String? email);
}

@Environment(Environment.prod)
@Environment(Environment.dev)
@Singleton(as: LocalDataSource)
class LocalDataSourceImpl implements LocalDataSource {
  final AppStorage _appStorage;
  LocalDataSourceImpl(this._appStorage);

  @override
  Future<void> clear() => _appStorage.clear();

  @override
  ThemeMode get appearance =>
      ThemeMode.values[_appStorage.read<int>("appearance") ?? 0];

  @override
  Future setAppearance(ThemeMode themeMode) {
    return _appStorage.write("appearance", themeMode.index);
  }

  @override
  String? get email => _appStorage.read("email");

  @override
  Future setEmail(String? email) {
    return _appStorage.write("email", email);
  }

  @override
  Locale? get locale {
    final languageCode = _appStorage.read<String>("locale");
    return languageCode == null ? null : Locale(languageCode);
  }

  @override
  Future setLocale(Locale locale) {
    return _appStorage.write("locale", locale.languageCode);
  }
}

@Environment(Environment.test)
@Singleton(as: LocalDataSource)
class TestLocalDataSourceImpl implements LocalDataSource {
  @override
  Future<void> clear() async {
    _email = null;
    _locale = null;
    _themeMode = ThemeMode.system;
  }

  String? _email;
  @override
  String? get email => _email;

  @override
  Future setEmail(String? email) async {
    _email = email;
    return;
  }

  Locale? _locale;
  @override
  Locale? get locale => _locale;

  @override
  Future setLocale(Locale locale) async {
    _locale = locale;
    return;
  }

  ThemeMode _themeMode = ThemeMode.system;
  @override
  ThemeMode get appearance => _themeMode;

  @override
  Future setAppearance(ThemeMode themeMode) async {
    _themeMode = themeMode;
    return;
  }
}
