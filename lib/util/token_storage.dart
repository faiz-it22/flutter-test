import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyToken = 'access_token';

  // Save the token after a successful login
  static Future saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  // Read the token when the app starts
  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  // Delete the token on logout
  static Future deleteToken() async {
    await _storage.delete(key: _keyToken);
  }
}