import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}import 'package:injectable/injectable.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/app.dart';
import 'package:{{name.snakeCase()}}/application/feature/home/home.dart';
import 'package:{{name.snakeCase()}}/application/router/app_router.dart';
import 'package:{{name.snakeCase()}}/core/di/locator.dart';
import 'package:{{name.snakeCase()}}/core/res/icons.dart';

void main() {
  setUp(() async {
    await setupDI(Environment.test);
    appRouter.go(AppRoutes.home);
  });
  tearDown(() => getIt.reset());

  String location() => appRouter.state.uri.path;
  Finder tab(IconData icon) => find.descendant(
      of: find.byType(BottomNavigationBar), matching: find.byIcon(icon));

  Future<void> pumpApp(WidgetTester tester) async {
{{#is_riverpod}}
    await tester.pumpWidget(const ProviderScope(child: App()));
{{/is_riverpod}}
{{^is_riverpod}}
    await tester.pumpWidget(const App());
{{/is_riverpod}}
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the home tab', (tester) async {
    await pumpApp(tester);

    expect(location(), AppRoutes.home);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('keeps the navigation stack of each tab', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.descendant(
        of: find.byType(AppBar), matching: find.byType(IconButton)));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.homeSettings);

    await tester.tap(tab(Icons.settings));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.settings);

    await tester.tap(tab(Icons.home));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.homeSettings);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.home);
  });

  testWidgets('changing the theme keeps the current page', (tester) async {
    await pumpApp(tester);
    await tester.tap(tab(Icons.settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.lightMode));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RadioListTile<ThemeMode>).at(1)); // dark
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.settings);
    final context = tester.element(find.byType(BottomNavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
