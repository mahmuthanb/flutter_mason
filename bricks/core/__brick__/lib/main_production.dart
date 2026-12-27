import 'package:{{name.snakeCase()}}/bootstrap.dart';
import 'package:{{name.snakeCase()}}/application/feature/app/app.dart';
import 'package:injectable/injectable.dart';

void main() async {
  bootstrap(() => const App(), Environment.prod);
}
