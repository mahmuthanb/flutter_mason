import 'package:material_ui/material_ui.dart';
{{#is_bloc}}import 'package:flutter_bloc/flutter_bloc.dart';
{{/is_bloc}}{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}{{#is_change_notifier}}import '{{{lib}}}/core/base/base_widget.dart';
{{/is_change_notifier}}{{#is_bloc}}import '{{{lib}}}/core/di/locator.dart';
{{/is_bloc}}import '{{{folder}}}{{name.snakeCase()}}_vm.dart';

{{#is_change_notifier}}
class {{name.pascalCase()}}Page extends StatefulWidget {
  const {{name.pascalCase()}}Page({super.key});
  @override
  State<{{name.pascalCase()}}Page> createState() => _{{name.pascalCase()}}PageState();
}

class _{{name.pascalCase()}}PageState
    extends BaseState<{{name.pascalCase()}}ViewModel, {{name.pascalCase()}}Page> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('{{name.pascalCase()}}Page')),
    );
  }
}
{{/is_change_notifier}}
{{#is_bloc}}
class {{name.pascalCase()}}Page extends StatelessWidget {
  const {{name.pascalCase()}}Page({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<{{name.pascalCase()}}ViewModel>(),
        child: const _{{name.pascalCase()}}View(),
      );
}

class _{{name.pascalCase()}}View extends StatelessWidget {
  const _{{name.pascalCase()}}View();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<{{name.pascalCase()}}ViewModel>().state;
    return Scaffold(
      appBar: AppBar(title: Text(state.title)),
    );
  }
}
{{/is_bloc}}
{{#is_riverpod}}
class {{name.pascalCase()}}Page extends ConsumerWidget {
  const {{name.pascalCase()}}Page({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch({{name.camelCase()}}ViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(state.title)),
    );
  }
}
{{/is_riverpod}}
