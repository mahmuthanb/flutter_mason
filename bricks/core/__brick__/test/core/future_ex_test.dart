import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{name.snakeCase()}}/core/extension/future_ex.dart';

void main() {
  const delay = Duration(seconds: 1);

  Future<BuildContext> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox(key: Key('page')))));
    return tester.element(find.byKey(const Key('page')));
  }

  testWidgets('showLoading shows the error and returns null', (tester) async {
    final context = await pumpPage(tester);
    Object? result = 'unset';
    Future<int>.delayed(delay, () => throw Exception('failed'))
        .showLoading(context)
        .then((value) => result = value);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay);
    await tester.pump(delay);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Exception: failed'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('showLoading closes even if the page is gone', (tester) async {
    final context = await pumpPage(tester);
    int? result;
    Future.delayed(delay, () => 5)
        .showLoading(context)
        .then((value) => result = value);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    await tester.pump(delay);
    await tester.pump(delay);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(result, 5);
  });
}
