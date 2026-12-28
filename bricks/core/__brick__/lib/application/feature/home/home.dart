{{#is_change_notifier}}import 'package:{{name.snakeCase()}}/core/base/base_widget.dart';
import 'package:{{name.snakeCase()}}/application/feature/home/home_vm.dart';
{{/is_change_notifier}}import 'package:{{name.snakeCase()}}/core/res/icons.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';
import 'package:{{name.snakeCase()}}/application/router/app_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

{{#is_change_notifier}}
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends BaseState<HomeViewModel, HomePage> {
{{/is_change_notifier}}
{{^is_change_notifier}}
class HomePage extends StatelessWidget {
  const HomePage({super.key});

{{/is_change_notifier}}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
      title: Text(context.l10n.home),
      actions: [
        IconButton(
            onPressed: () {
              context.go(AppRoutes.homeSettings);
            },
            icon: const Icon(AppIcons.settings))
      ],
    ));
  }
}
