import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for local key-value persistence.
abstract interface class StorageService {
  Future<void> writeString(String key, String value);
  String? readString(String key);
  Future<void> writeBool(String key, bool value);
  bool? readBool(String key);
  Future<void> remove(String key);
  Future<void> clear();
}

/// Persistent storage backed by [SharedPreferences].
final class SharedPreferencesStorageService implements StorageService {
  SharedPreferencesStorageService(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> writeString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  String? readString(String key) => _prefs.getString(key);

  @override
  Future<void> writeBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  @override
  bool? readBool(String key) => _prefs.getBool(key);

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  @override
  Future<void> clear() async {
    await _prefs.clear();
  }
}

/// Default in-memory storage implementation (swap with SharedPreferences/GetStorage).
final class InMemoryStorageService implements StorageService {
  final Map<String, Object> _store = {};

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }

  @override
  String? readString(String key) => _store[key] as String?;

  @override
  Future<void> writeBool(String key, bool value) async {
    _store[key] = value;
  }

  @override
  bool? readBool(String key) => _store[key] as bool?;

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
