# page

Creates a page and its view model. The state management (ChangeNotifier, Riverpod or Bloc) is detected from the `pubspec.yaml` of the app.

```sh
mason make page --name profile -o lib/application/feature
```

```
lib/application/feature/profile/
├── profile.dart       ProfilePage
└── profile_vm.dart    ProfileViewModel
```

Run `dart run build_runner build` afterwards (not needed with Riverpod), then add the page to `lib/application/router/app_router.dart`.

The page uses classes from an app created with the [core](../core) brick.
