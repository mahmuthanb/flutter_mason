# {{{name}}}

{{{description}}}

## Getting started

Generated code is not in git, so create it after cloning:

```sh
flutter pub get
flutter gen-l10n
dart run build_runner build
```

Then run the app:

```sh
flutter run -t lib/main_development.dart
```

Run `build_runner` again after changing a service, an injectable class, an asset or `assets/colors.xml`.

## Environments

There are two entry points. Both build the same app (same bundle id); only the registered dependencies differ.

| Entry point | API address | `AppService` |
| --- | --- | --- |
| `lib/main_development.dart` | `AppConfigDevImpl` | `MockAppService` |
| `lib/main_production.dart` | `AppConfigProdImpl` | the real API |

The addresses are in `lib/core/config/app_config.dart`. Replace the `example.com` placeholders before running the production entry point.
{{#has_ios}}
The forced update page opens the App Store; put the address of your app in `lib/application/feature/app/app.dart`.
{{/has_ios}}
## Structure

```
lib/
├── application/
│   ├── feature/     one folder per page, with its view model and data
│   └── router/      go_router routes
└── core/            DI, networking, storage, theme, translations, helpers
```

View models use {{#is_change_notifier}}`ChangeNotifier`, through `BaseViewModel` and `BaseState`{{/is_change_notifier}}{{#is_riverpod}}Riverpod `Notifier` classes{{/is_riverpod}}{{#is_bloc}}Bloc `Cubit` classes{{/is_bloc}}. Services and repositories are registered with `injectable` and read with `getIt`.

## Adding a feature

The [flutter_mason](https://github.com/mahmuthanb/flutter_mason) bricks create the files:

```sh
mason make page --name profile -o lib/application/feature
mason make repository --name profile -o lib/application/feature/profile/data/repository
mason make service --name profile -o lib/application/feature/profile/data/service
dart run build_runner build
```

Add the page to `lib/application/router/app_router.dart`, and the service to `lib/core/di/module/api_module.dart`.

## Translations

Texts are in `assets/arb/app_<language>.arb`{{#is_multilingual}}; add every key to all of the files{{/is_multilingual}}. After changing them, run `flutter gen-l10n` and use the text with `context.l10n.<key>`.

To add a language, create its `.arb` file{{#has_ios}} and add its code to `CFBundleLocalizations` in `ios/Runner/Info.plist`{{/has_ios}}.

## Colors, font and icon

- Colors: `assets/colors.xml`, then run `build_runner`
- Font: `lib/core/res/theme.dart`
- Launcher icon: replace the images in `assets/flavor`, then run `dart run flutter_launcher_icons`

## Checks

```sh
flutter analyze
flutter test
```

## Release builds

```sh
{{#has_android}}flutter build appbundle -t lib/main_production.dart --obfuscate --split-debug-info=build/symbols
{{/has_android}}{{#has_ios}}flutter build ipa -t lib/main_production.dart --obfuscate --split-debug-info=build/symbols
{{/has_ios}}```

Keep `build/symbols` of every release: it is needed to read the crash reports.
