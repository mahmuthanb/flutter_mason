# service

Creates a [Retrofit](https://pub.dev/packages/retrofit) service.

```sh
mason make service --name profile -o lib/application/feature/profile/data/service
```

Register it in `lib/core/di/module/api_module.dart`, then run `dart run build_runner build`:

```dart
@lazySingleton
ProfileService get profileService => ProfileService(injectRetrofitAPI);
```
