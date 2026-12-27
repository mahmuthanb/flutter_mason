# repository

Creates a repository interface and its implementation, registered with `injectable`.

```sh
mason make repository --name profile -o lib/application/feature/profile/data/repository
dart run build_runner build
```

```
profile_repository.dart         ProfileRepository
profile_repository_impl.dart    ProfileRepositoryImpl
```

Read it with `getIt<ProfileRepository>()`, or take it as a constructor parameter in an injectable class.
