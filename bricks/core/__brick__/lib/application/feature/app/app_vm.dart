{{#is_riverpod}}import 'dart:async';
{{/is_riverpod}}{{#is_change_notifier}}import 'package:{{name.snakeCase()}}/core/base/base_view_model.dart';
{{/is_change_notifier}}{{#is_riverpod}}import 'package:{{name.snakeCase()}}/core/di/locator.dart';
{{/is_riverpod}}import 'package:{{name.snakeCase()}}/core/logger.dart';
import 'package:{{name.snakeCase()}}/core/source/local_data_source.dart';
import 'package:{{name.snakeCase()}}/core/siren/siren.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/data/repository/app_repository.dart';
import 'package:material_ui/material_ui.dart';
{{#is_bloc}}import 'package:flutter_bloc/flutter_bloc.dart';
{{/is_bloc}}{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}{{^is_riverpod}}import 'package:injectable/injectable.dart';
{{/is_riverpod}}import 'package:package_info_plus/package_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

{{^is_change_notifier}}
class AppState {
  const AppState({
    required this.appearance,
    this.isConnect = true,
    this.sirenType = SirenType.none,
  });
  final ThemeMode appearance;
  final bool isConnect;
  final SirenType sirenType;

  AppState copyWith({
    ThemeMode? appearance,
    bool? isConnect,
    SirenType? sirenType,
  }) =>
      AppState(
        appearance: appearance ?? this.appearance,
        isConnect: isConnect ?? this.isConnect,
        sirenType: sirenType ?? this.sirenType,
      );
}

{{/is_change_notifier}}
{{#is_change_notifier}}
@singleton
class AppViewModel extends BaseViewModel {
  final PackageInfo _packageInfo;
  final AppRepository _appRepository;
  final Connectivity _connectivity;
  final LocalDataSource _localDataSource;
  AppViewModel(this._localDataSource, this._packageInfo, this._connectivity,
      this._appRepository) {
    _checkForUpdate();
    _checkConnectivity();
  }
  ConnectivityResult _connectivityStatus = ConnectivityResult.other;
  bool get isConnect => _connectivityStatus != ConnectivityResult.none;
  void _checkConnectivity() {
    _connectivity.onConnectivityChanged.listen((event) {
      _connectivityStatus = event.first;
      notifyListeners();
    });
  }

  ThemeMode get appearance => _localDataSource.appearance;
  Future setDarkMode(ThemeMode appearance) =>
      _localDataSource.setAppearance(appearance).then((value) {
        notifyListeners();
      });
  SirenType sirenType = SirenType.none;
{{/is_change_notifier}}
{{#is_bloc}}
@singleton
class AppViewModel extends Cubit<AppState> {
  final PackageInfo _packageInfo;
  final AppRepository _appRepository;
  final Connectivity _connectivity;
  final LocalDataSource _localDataSource;
  AppViewModel(this._localDataSource, this._packageInfo, this._connectivity,
      this._appRepository)
      : super(AppState(appearance: _localDataSource.appearance)) {
    _checkForUpdate();
    _checkConnectivity();
  }

  void _checkConnectivity() {
    _connectivity.onConnectivityChanged.listen((event) {
      emit(state.copyWith(isConnect: event.first != ConnectivityResult.none));
    });
  }

  Future<void> setDarkMode(ThemeMode appearance) async {
    await _localDataSource.setAppearance(appearance);
    emit(state.copyWith(appearance: appearance));
  }
{{/is_bloc}}
{{#is_riverpod}}
final appViewModelProvider =
    NotifierProvider<AppViewModel, AppState>(AppViewModel.new);

class AppViewModel extends Notifier<AppState> {
  final _packageInfo = getIt<PackageInfo>();
  final _appRepository = getIt<AppRepository>();
  final _connectivity = getIt<Connectivity>();
  final _localDataSource = getIt<LocalDataSource>();

  @override
  AppState build() {
    unawaited(_checkForUpdate());
    _checkConnectivity();
    return AppState(appearance: _localDataSource.appearance);
  }

  void _checkConnectivity() {
    final subscription = _connectivity.onConnectivityChanged.listen((event) {
      state = state.copyWith(isConnect: event.first != ConnectivityResult.none);
    });
    ref.onDispose(subscription.cancel);
  }

  Future<void> setDarkMode(ThemeMode appearance) async {
    await _localDataSource.setAppearance(appearance);
    state = state.copyWith(appearance: appearance);
  }
{{/is_riverpod}}

  Locale? get locale => _localDataSource.locale;
  Future setLocale(Locale locale) => _localDataSource.setLocale(locale);

  String get packageName => _packageInfo.packageName;
  Future<void> _checkForUpdate() async {
    try {
      final minVersion = await _appRepository.getAppVersion();
{{#is_riverpod}}
      if (!ref.mounted) return;
{{/is_riverpod}}
      Siren()
        ..majorUpdateAlertType = SirenType.force
        ..minorUpdateAlertType = SirenType.option
        ..patchUpdateAlertType = SirenType.skip
        ..checkVersionName(
            minVersion: minVersion,
            currentVersion: _packageInfo.version,
            onDetectNewVersion: (version, type) {
{{#is_change_notifier}}
              sirenType = type;
              notifyListeners();
{{/is_change_notifier}}
{{#is_bloc}}
              emit(state.copyWith(sirenType: type));
{{/is_bloc}}
{{#is_riverpod}}
              state = state.copyWith(sirenType: type);
{{/is_riverpod}}
            });
    } catch (error) {
      // The app stays usable when the version check fails.
      Log.e(error.toString(), tag: "AppViewModel");
    }
  }
}
