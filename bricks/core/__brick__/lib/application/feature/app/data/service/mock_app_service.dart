import 'package:{{name.snakeCase()}}/application/feature/app/data/service/app_service.dart';

class MockAppService implements AppService {
  MockAppService();

  @override
  Future<String> getAppVersion() async {
    return "1.0.0";
  }
}
