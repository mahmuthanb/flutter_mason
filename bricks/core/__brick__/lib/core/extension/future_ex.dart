import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/core/interceptor/error_interceptor.dart';
import 'package:{{name.snakeCase()}}/core/res/l10n/l10n.dart';
import 'package:{{name.snakeCase()}}/core/util/alert_message.dart';
import 'package:{{name.snakeCase()}}/core/util/loading_dialog.dart';

extension FutureExtension<T> on Future<T> {
  Future<T> setData(Function(T) function) async {
    function.call(await this);
    return this;
  }

  /// Shows the error in a snackbar and completes with null when this fails.
  Future<T?> handleErrorWithSnackbar(BuildContext context) async {
    try {
      return await this;
    } catch (error) {
      if (context.mounted) {
        context.showSnackBar(
          error is BaseError
              ? error.localized(context.l10n)
              : error.toString(),
          status: AlertStatus.error,
        );
      }
      return null;
    }
  }

  /// Shows a loading dialog until this completes. Errors are handled as in
  /// [handleErrorWithSnackbar].
  Future<T?> showLoading(BuildContext context) async {
    final loading = LoadingDialog.show(context);
    try {
      return await handleErrorWithSnackbar(context);
    } finally {
      loading.close();
    }
  }
}
