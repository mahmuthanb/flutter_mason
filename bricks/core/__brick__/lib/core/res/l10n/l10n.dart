import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The app's own texts and those of the Material and Cupertino widgets.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension FullName on Locale {
  String fullName() {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'tr':
        return 'Türkçe';
    }
    return '';
  }
}

extension ResolveLocale on Locale? {
  /// The supported locale with the same language, or the first supported one.
  Locale resolveIn(Iterable<Locale> supportedLocales) =>
      supportedLocales.firstWhere(
        (locale) => locale.languageCode == this?.languageCode,
        orElse: () => supportedLocales.first,
      );
}
