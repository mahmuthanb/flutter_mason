import 'dart:io';
{{#is_change_notifier}}import 'package:{{name.snakeCase()}}/core/base/base_widget.dart';
{{/is_change_notifier}}{{#is_bloc}}import 'package:{{name.snakeCase()}}/core/di/locator.dart';
{{/is_bloc}}import 'package:{{name.snakeCase()}}/core/res/theme.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/app_localizations.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';
import 'package:{{name.snakeCase()}}/application/feature/no_connectivity/no_connectivity.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/app_vm.dart';
import 'package:{{name.snakeCase()}}/application/router/app_router.dart';
import 'package:{{name.snakeCase()}}/core/siren/siren.dart';
import 'package:flutter/material.dart';
{{#is_bloc}}import 'package:flutter_bloc/flutter_bloc.dart';
{{/is_bloc}}{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}import 'package:url_launcher/url_launcher.dart';

{{#is_change_notifier}}
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends BaseState<AppViewModel, App> {
  @override
  Widget build(BuildContext context) {
{{/is_change_notifier}}
{{#is_riverpod}}
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appViewModelProvider);
    final viewModel = ref.read(appViewModelProvider.notifier);
{{/is_riverpod}}
{{#is_bloc}}
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: getIt<AppViewModel>(),
        child: const _AppView(),
      );
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AppViewModel>();
    final state = viewModel.state;
{{/is_bloc}}
    return MaterialApp.router(
        theme: LightTheme().theme(),
        darkTheme: DarkTheme().theme(),
        themeMode: {{state}}.appearance,
        routerConfig: appRouter,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeResolutionCallback: (locale, supportedLocales) {
          // Android: the language is chosen in the app (settings page).
          // Others: the system decides, we only store the result.
          if (Platform.isAndroid) {
            return (viewModel.locale ?? locale).resolveIn(supportedLocales);
          }
          final resolved = locale.resolveIn(supportedLocales);
          if (viewModel.locale != resolved) viewModel.setLocale(resolved);
          return resolved;
        },
        builder: (context, child) {
          if ({{state}}.sirenType == SirenType.force) {
            return ForceUpdatePage(update: () {
              if (Platform.isIOS) {
                launchUrl(Uri.parse(
                    "https://apps.apple.com/tr/app/{appname}/{appId}"));
              }

              if (Platform.isAndroid) {
                launchUrl(Uri.parse(
                    "https://play.google.com/store/apps/details?id=${viewModel.packageName}"));
              }
            });
          }
          return GestureDetector(
            child: Stack(
              children: [
                child!,
                if (!{{state}}.isConnect) const NoConnectivityPage()
              ],
            ),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          );
        },
        supportedLocales: AppLocalizations.supportedLocales);
  }
}
