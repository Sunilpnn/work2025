import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthSessionService {
  AuthSessionService._();

  static final AuthSessionService instance = AuthSessionService._();

  static const String _accessTokenKey = 'access_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _isInitialized = false;

  Future<void> ensureInitialized(String webClientId) async {
    if (_isInitialized) {
      return;
    }
    // Initialize google_sign_in once with webClientId
    _isInitialized = true;
  }

  Future<bool> exchangeGoogleIdToken(String idToken) async {
    final Uri uri = Uri.parse('http://localhost:8080/api/auth/google');
    final http.Response response = await http.post(
      uri,
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(<String, String>{'idToken': idToken}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      final String? appToken = data['accessToken'] as String?;
      if (appToken != null && appToken.isNotEmpty) {
        await _storage.write(key: _accessTokenKey, value: appToken);
        return true;
      }
    }
    return false;
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _accessTokenKey);
  }
}