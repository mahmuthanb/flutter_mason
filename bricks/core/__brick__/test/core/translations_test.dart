import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{name.snakeCase()}}/application/feature/no_connectivity/no_connectivity.dart';
import 'package:{{name.snakeCase()}}/core/extension/future_ex.dart';
import 'package:{{name.snakeCase()}}/core/interceptor/error_interceptor.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/app_localizations.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';
import 'package:{{name.snakeCase()}}/core/siren/siren.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);
    Widget app(Widget home) => MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        );

    testWidgets('full screen messages are in $locale', (tester) async {
      await tester.pumpWidget(app(const NoConnectivityPage()));
      expect(find.text(l10n.noConnectionTitle), findsOneWidget);
      expect(find.text(l10n.noConnectionMessage), findsOneWidget);

      await tester.pumpWidget(app(ForceUpdatePage(update: () {})));
      expect(find.text(l10n.updateTitle), findsOneWidget);
      expect(find.text(l10n.updateMessage), findsOneWidget);
      expect(find.text(l10n.update), findsOneWidget);
    });

    testWidgets('Material widgets are in $locale', (tester) async {
      await tester.pumpWidget(app(const Scaffold()));
      final context = tester.element(find.byType(Scaffold));
      final expected = await GlobalMaterialLocalizations.delegate.load(locale);
      expect(MaterialLocalizations.of(context).cancelButtonLabel,
          expected.cancelButtonLabel);
    });

    testWidgets('network errors are shown in $locale', (tester) async {
      await tester.pumpWidget(app(const Scaffold(body: SizedBox())));
      final context = tester.element(find.byType(SizedBox).first);
      final source = DioException(requestOptions: RequestOptions());

      await Future<void>.error(DeadlineExceededException(source))
          .handleErrorWithSnackbar(context);
      await tester.pump();

      expect(find.text(l10n.errorTimeout), findsOneWidget);
    });
  }
}
