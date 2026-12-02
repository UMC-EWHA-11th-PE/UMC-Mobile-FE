import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TokenStorage {
  Future<void> saveAccessToken(String token);
  Future<String?> readAccessToken();
  Future<void> deleteAccessToken();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage(this._storage);

  static const _key = 'movielog.access_token';
  final FlutterSecureStorage _storage;

  @override
  Future<void> saveAccessToken(String token) {
    return _storage.write(key: _key, value: token);
  }

  @override
  Future<String?> readAccessToken() {
    return _storage.read(key: _key);
  }

  @override
  Future<void> deleteAccessToken() {
    return _storage.delete(key: _key);
  }
}