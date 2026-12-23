import 'package:elearning_app/core/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

void main() {
  test('write puis read renvoie le jeton sous la cle auth_token', () async {
    final store = _FakeStore();
    final storage = TokenStorage(store: store);

    await storage.write('jeton123');

    expect(await storage.read(), 'jeton123');
    expect(store.values['auth_token'], 'jeton123');
    expect(store.values.length, 1);
  });

  test('clear efface le jeton', () async {
    final store = _FakeStore();
    final storage = TokenStorage(store: store);
    await storage.write('jeton123');

    await storage.clear();

    expect(await storage.read(), isNull);
    expect(store.values, isEmpty);
  });
}
