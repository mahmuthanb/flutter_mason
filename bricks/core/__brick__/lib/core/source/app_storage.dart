import 'package:{{name.snakeCase()}}/core/logger.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Key-value storage backed by the iOS Keychain / Android Keystore.
///
/// All values are loaded once at startup, so reads are synchronous.
class AppStorage {
  AppStorage._(this._storage, this._cache);
  final FlutterSecureStorage _storage;
  final Map<String, String> _cache;

  static Future<AppStorage> create(FlutterSecureStorage storage) async {
    try {
      return AppStorage._(storage, {...await storage.readAll()});
    } catch (error) {
      // An unreadable store must not prevent the app from starting.
      Log.e(error.toString(), tag: "AppStorage");
      return AppStorage._(storage, {});
    }
  }

  T? read<T>(String key) {
    final data = _cache[key];
    if (data == null) return null;
    switch (T) {
      case const (int):
        return int.parse(data) as T;
      case const (double):
        return double.parse(data) as T;
      case const (num):
        return num.parse(data) as T;
      case const (bool):
        return (data == 'true') as T;
      case const (String):
        return data as T;
      default:
        throw Exception('Not yet implemented $key');
    }
  }

  /// Writes [value], or removes [key] when [value] is null.
  Future<void> write(String key, Object? value) {
    if (value == null) {
      _cache.remove(key);
      return _storage.delete(key: key);
    }
    final data = value.toString();
    _cache[key] = data;
    return _storage.write(key: key, value: data);
  }

  /// Removes all values.
  Future<void> clear() {
    _cache.clear();
    return _storage.deleteAll();
  }
}
