{{#is_change_notifier}}import 'package:{{name.snakeCase()}}/core/base/base_view_model.dart';
{{/is_change_notifier}}{{#is_riverpod}}import 'package:{{name.snakeCase()}}/core/di/locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}{{#is_bloc}}import 'package:flutter_bloc/flutter_bloc.dart';
{{/is_bloc}}{{^is_riverpod}}import 'package:injectable/injectable.dart';
{{/is_riverpod}}import 'package:package_info_plus/package_info_plus.dart';

{{#is_change_notifier}}
@injectable
class SettingsViewModel extends BaseViewModel {
  final PackageInfo _packageInfo;
  SettingsViewModel(this._packageInfo);

  String get appVersion =>
      "${_packageInfo.version} (${_packageInfo.buildNumber})";
  String get appName => _packageInfo.appName;
}
{{/is_change_notifier}}
{{^is_change_notifier}}
class SettingsState {
  SettingsState.from(PackageInfo info)
      : appName = info.appName,
        appVersion = "${info.version} (${info.buildNumber})";
  final String appName;
  final String appVersion;
}

{{/is_change_notifier}}
{{#is_bloc}}
@injectable
class SettingsViewModel extends Cubit<SettingsState> {
  SettingsViewModel(PackageInfo packageInfo)
      : super(SettingsState.from(packageInfo));
}
{{/is_bloc}}
{{#is_riverpod}}
final settingsViewModelProvider =
    NotifierProvider.autoDispose<SettingsViewModel, SettingsState>(
        SettingsViewModel.new);

class SettingsViewModel extends Notifier<SettingsState> {
  @override
  SettingsState build() => SettingsState.from(getIt<PackageInfo>());
}
{{/is_riverpod}}
