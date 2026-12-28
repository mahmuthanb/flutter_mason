{{#is_change_notifier}}import 'package:{{name.snakeCase()}}/core/base/base_widget.dart';
import 'package:{{name.snakeCase()}}/application/feature/root/root_vm.dart';
{{/is_change_notifier}}import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

{{#is_change_notifier}}
class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends BaseState<RootViewModel, RootPage> {
{{/is_change_notifier}}
{{^is_change_notifier}}
class RootPage extends StatelessWidget {
  RootPage({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

{{/is_change_notifier}}
  // The order must match the branches in app_router.dart.
  final List<NavItemModel> _items = [
    NavItemModel(icon: Icons.home, label: (c) => c.l10n.home),
    NavItemModel(icon: Icons.settings, label: (c) => c.l10n.settings),
  ];

  @override
  Widget build(BuildContext context) {
{{#is_change_notifier}}
    final navigationShell = widget.navigationShell;
{{/is_change_notifier}}
    return Scaffold(
        body: navigationShell,
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: navigationShell.currentIndex,
          onTap: navigationShell.goBranch,
          items: _items
              .map((e) => BottomNavigationBarItem(
                    icon: Icon(e.icon),
                    label: e.label(context),
                  ))
              .toList(),
        ));
  }
}

class NavItemModel {
  NavItemModel({required this.icon, required this.label});
  final IconData icon;
  final String Function(BuildContext context) label;
}
