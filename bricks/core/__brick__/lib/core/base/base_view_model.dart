// Flutter imports:
import 'package:material_ui/material_ui.dart';

class BaseViewModel extends ChangeNotifier {
  bool _isDispose = false;

  @override
  void dispose() {
    _isDispose = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDispose) {
      super.notifyListeners();
    }
  }
}
