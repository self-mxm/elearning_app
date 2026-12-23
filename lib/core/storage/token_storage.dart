import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Accès clé/valeur sécurisé, abstrait pour les tests.
abstract interface class SecureKeyValueStore {
  Future<String?> read({required String key});

  Future<void> write({required String key, required String value});

  Future<void> delete({required String key});
}

/// Implémentation réelle avec `flutter_secure_storage`.
class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

/// Seul point d'accès au jeton de connexion, stocké sur le téléphone.
class TokenStorage {
  TokenStorage({SecureKeyValueStore? store})
      : _store = store ?? FlutterSecureKeyValueStore();

  /// Clé de stockage du jeton.
  static const String storageKey = 'auth_token';

  final SecureKeyValueStore _store;

  Future<String?> read() => _store.read(key: storageKey);

  Future<void> write(String token) =>
      _store.write(key: storageKey, value: token);

  Future<void> clear() => _store.delete(key: storageKey);
}
