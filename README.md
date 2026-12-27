# flutter_mason

[![Bricks](https://github.com/mahmuthanb/flutter_mason/actions/workflows/bricks.yml/badge.svg)](https://github.com/mahmuthanb/flutter_mason/actions/workflows/bricks.yml)

[Mason](https://docs.brickhub.dev) bricks that create a ready to run Flutter app, then its pages, repositories and services.

![The setup screen: a form next to a phone preview](docs/setup_screen.png)

## Quick start

You need Flutter with Dart 3.13 or newer.

```sh
dart pub global activate mason_cli
dart pub global activate --source git https://github.com/mahmuthanb/flutter_mason --git-path setup_ui
flutter_mason
```

The setup screen opens in your browser. Fill in the form and press **Create app**. It runs only on your computer.

If the `flutter_mason` command is not found, run `dart pub global run flutter_mason`.

### In the terminal

The same questions, without the browser:

```sh
mason init
mason add core --git-url https://github.com/mahmuthanb/flutter_mason --git-path bricks/core
mason make core -o my_app
```

To skip the questions, put the answers in a file and add `-c answers.json`:

```json
{
  "name": "My App",
  "org": "com.example",
  "description": "A new Flutter project.",
  "state_management": "riverpod",
  "platforms": ["android", "ios"],
  "languages": ["en", "tr"],
  "primary_color": "#4B87B9",
  "font": "Poppins"
}
```

### Run the app

Platform folders, packages and generated code are already in place:

```sh
cd my_app
flutter run -t lib/main_development.dart
```

## What you get

| | |
| --- | --- |
| State management | ChangeNotifier, Riverpod or Bloc |
| Navigation | go_router, with a bottom bar that keeps the state of each tab |
| Dependency injection | get_it and injectable, with development, production and test environments |
| Networking | dio and retrofit, with error handling and logging; a mock service in development |
| Storage | flutter_secure_storage (iOS Keychain, Android Keystore) |
| Design | light and dark theme, your color and Google Fonts font |
| Languages | English and Turkish |
| Ready pages | home, settings (language, appearance, version, licenses), no connection, forced update |
| Tests | example unit and widget tests |

The app supports Android and iOS. It comes with its own README about environments, translations and release builds.

## Add a feature

Add the bricks once, in the folder of your app:

```sh
mason init
mason add page --git-url https://github.com/mahmuthanb/flutter_mason --git-path bricks/page
mason add repository --git-url https://github.com/mahmuthanb/flutter_mason --git-path bricks/repository
mason add service --git-url https://github.com/mahmuthanb/flutter_mason --git-path bricks/service
```

Then create the files:

```sh
mason make page --name profile -o lib/application/feature
mason make repository --name profile -o lib/application/feature/profile/data/repository
mason make service --name profile -o lib/application/feature/profile/data/service
dart run build_runner build
```

| Brick | Creates |
| --- | --- |
| [page](bricks/page) | `ProfilePage` and `ProfileViewModel`, for the state management your app uses |
| [repository](bricks/repository) | `ProfileRepository` and `ProfileRepositoryImpl` |
| [service](bricks/service) | `ProfileService`, a retrofit client |

Finally, add the page to `lib/application/router/app_router.dart`:

```dart
GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
```

Open it with `context.push('/profile')`. To register the service, see its [README](bricks/service).

## Work on the bricks

```
bricks/      the templates (__brick__) and their hooks
setup_ui/    the setup screen; its form is built from bricks/core/brick.yaml
tool/        verify_bricks.sh
```

`verify_bricks.sh` creates an app from your local bricks, adds a page, a repository and a service, then runs the analyzer and the tests. GitHub Actions does the same for every push, every pull request and once a week.

```sh
tool/verify_bricks.sh            # ChangeNotifier
tool/verify_bricks.sh riverpod
tool/verify_bricks.sh bloc
```

To open the setup screen from the source:

```sh
cd setup_ui
dart run bin/flutter_mason.dart
```

## License

[MIT](LICENSE)

---

If this is useful to you, a star helps others find it.
