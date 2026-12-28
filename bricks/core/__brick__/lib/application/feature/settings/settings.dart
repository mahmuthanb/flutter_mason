import 'dart:io';
{{#is_change_notifier}}import 'package:{{name.snakeCase()}}/core/base/base_widget.dart';
{{/is_change_notifier}}{{^is_riverpod}}import 'package:{{name.snakeCase()}}/core/di/locator.dart';
{{/is_riverpod}}import 'package:{{name.snakeCase()}}/core/res/icons.dart';

import 'package:{{name.snakeCase()}}/core/res/l10n/app_localizations.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/app_vm.dart';
import 'package:{{name.snakeCase()}}/application/feature/settings/settings_vm.dart';
import 'package:material_ui/material_ui.dart';
{{#is_bloc}}import 'package:flutter_bloc/flutter_bloc.dart';
{{/is_bloc}}{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}import 'package:app_settings/app_settings.dart';
import 'package:restart_app/restart_app.dart';

{{#is_change_notifier}}
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends BaseState<SettingsViewModel, SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final appViewModel = getIt<AppViewModel>();
{{/is_change_notifier}}
{{#is_riverpod}}
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final appState = ref.watch(appViewModelProvider);
    final appViewModel = ref.read(appViewModelProvider.notifier);
{{/is_riverpod}}
{{#is_bloc}}
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<SettingsViewModel>(),
        child: const _SettingsView(),
      );
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SettingsViewModel>().state;
    final appViewModel = context.watch<AppViewModel>();
    final appState = appViewModel.state;
{{/is_bloc}}
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Divider(),
            ListTile(
              onTap: () {
                if (Platform.isIOS) {
                  AppSettings.openAppSettings(type: AppSettingsType.appLocale);
                } else if (Platform.isAndroid) {
                  showModalBottomSheet<Locale?>(
                      showDragHandle: true,
                      context: context,
                      useRootNavigator: true,
                      builder: (c) => ListView.builder(
                          shrinkWrap: true,
                          itemCount: AppLocalizations.supportedLocales.length,
                          itemBuilder: (c, i) {
                            var item = AppLocalizations.supportedLocales[i];
                            return ListTile(
                              onTap: () {
                                Navigator.pop(c, item);
                              },
                              title: Text(item.fullName()),
                            );
                          })).then((value) async {
                    if (value != null) {
                      await appViewModel.setLocale(value);
                      Restart.restartApp();
                    }
                  });
                }
              },
              title: Text(context.l10n.language),
              leading: const Icon(AppIcons.language),
              trailing: const Icon(AppIcons.chevronRight),
            ),
            const Divider(),
            ListTile(
              title: Text(context.l10n.appearance),
              onTap: () {
                showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    useRootNavigator: true,
                    builder: (c) => SingleChildScrollView(
                          child: SafeArea(
                            child: RadioGroup<ThemeMode>(
                              groupValue: {{app_state}}.appearance,
                              onChanged: (appearance) {
                                if (appearance == null) return;
                                appViewModel.setDarkMode(appearance);
                                Navigator.pop(c);
                              },
                              child: Column(
                                children: [
                                  RadioListTile(
                                    value: ThemeMode.light,
                                    title: Text(context.l10n.light),
                                  ),
                                  RadioListTile(
                                    value: ThemeMode.dark,
                                    title: Text(context.l10n.dark),
                                  ),
                                  RadioListTile(
                                    value: ThemeMode.system,
                                    title: Text(context.l10n.systemDefault),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ));
              },
              leading: const Icon(AppIcons.lightMode),
              trailing: const Icon(AppIcons.chevronRight),
            ),
            const Divider(),
            ListTile(
              title: Text(context.l10n.version),
              leading: const Icon(AppIcons.version),
              subtitle: Text({{state}}.appVersion),
            ),
            const Divider(),
            ListTile(
              title: Text(context.l10n.licenses),
              leading: const Icon(AppIcons.license),
              trailing: const Icon(AppIcons.chevronRight),
              onTap: () {
                showLicensePage(
                    context: context,
                    useRootNavigator: true,
                    applicationName: {{state}}.appName,
                    applicationVersion: {{state}}.appVersion);
              },
            )
          ],
        ),
      ),
    );
  }
}
