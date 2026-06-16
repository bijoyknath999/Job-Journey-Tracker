import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _portalCredentialPrefix = 'portal_cred_';
  static const _encryptionKeyKey = 'app_encryption_key';
  static const _authTokenKey = 'auth_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';

  static Future<void> savePortalCredentials({
    required String jobId,
    required String username,
    required String password,
  }) async {
    await Future.wait([
      _storage.write(
        key: '${_portalCredentialPrefix}${jobId}_username',
        value: username,
      ),
      _storage.write(
        key: '${_portalCredentialPrefix}${jobId}_password',
        value: password,
      ),
    ]);
  }

  static Future<({String? username, String? password})> getPortalCredentials(
    String jobId,
  ) async {
    final results = await Future.wait([
      _storage.read(key: '${_portalCredentialPrefix}${jobId}_username'),
      _storage.read(key: '${_portalCredentialPrefix}${jobId}_password'),
    ]);
    return (username: results[0], password: results[1]);
  }

  static Future<void> deletePortalCredentials(String jobId) async {
    await Future.wait([
      _storage.delete(key: '${_portalCredentialPrefix}${jobId}_username'),
      _storage.delete(key: '${_portalCredentialPrefix}${jobId}_password'),
    ]);
  }

  static Future<String?> getEncryptionKey() =>
      _storage.read(key: _encryptionKeyKey);

  static Future<void> saveEncryptionKey(String key) =>
      _storage.write(key: _encryptionKeyKey, value: key);

  static Future<String?> getAuthToken() => _storage.read(key: _authTokenKey);

  static Future<void> saveAuthToken(String token) =>
      _storage.write(key: _authTokenKey, value: token);

  static Future<String?> getRefreshToken() =>
      _storage.read(key: _refreshTokenKey);

  static Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshTokenKey, value: token);

  static Future<String?> getUserId() => _storage.read(key: _userIdKey);

  static Future<void> saveUserId(String userId) =>
      _storage.write(key: _userIdKey, value: userId);

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  static Future<void> clearAuthData() async {
    await Future.wait([
      _storage.delete(key: _authTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _userIdKey),
    ]);
  }
}
