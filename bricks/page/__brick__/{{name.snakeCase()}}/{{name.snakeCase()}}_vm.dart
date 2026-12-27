{{#is_change_notifier}}import '{{{lib}}}/core/base/base_view_model.dart';
{{/is_change_notifier}}{{#is_bloc}}import 'package:flutter_bloc/flutter_bloc.dart';
{{/is_bloc}}{{#is_riverpod}}import 'package:flutter_riverpod/flutter_riverpod.dart';
{{/is_riverpod}}{{^is_riverpod}}import 'package:injectable/injectable.dart';
{{/is_riverpod}}

{{#is_change_notifier}}
@injectable
class {{name.pascalCase()}}ViewModel extends BaseViewModel {
  {{name.pascalCase()}}ViewModel();
}
{{/is_change_notifier}}
{{^is_change_notifier}}
class {{name.pascalCase()}}State {
  const {{name.pascalCase()}}State({this.title = '{{name.pascalCase()}}Page'});
  final String title;
}

{{/is_change_notifier}}
{{#is_bloc}}
@injectable
class {{name.pascalCase()}}ViewModel extends Cubit<{{name.pascalCase()}}State> {
  {{name.pascalCase()}}ViewModel() : super(const {{name.pascalCase()}}State());
}
{{/is_bloc}}
{{#is_riverpod}}
final {{name.camelCase()}}ViewModelProvider =
    NotifierProvider.autoDispose<{{name.pascalCase()}}ViewModel, {{name.pascalCase()}}State>(
        {{name.pascalCase()}}ViewModel.new);

class {{name.pascalCase()}}ViewModel extends Notifier<{{name.pascalCase()}}State> {
  @override
  {{name.pascalCase()}}State build() => const {{name.pascalCase()}}State();
}
{{/is_riverpod}}
