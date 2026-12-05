/// Abstraction for local key-value persistence.
abstract interface class StorageService {
  Future<void> writeString(String key, String value);
  String? readString(String key);
  Future<void> writeBool(String key, bool value);
  bool? readBool(String key);
  Future<void> remove(String key);
  Future<void> clear();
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
