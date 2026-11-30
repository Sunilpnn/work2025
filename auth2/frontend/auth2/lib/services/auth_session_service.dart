import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthSessionService {
  AuthSessionService._({http.Client? client})
      : _client = client ?? http.Client();

  static final AuthSessionService instance =
      AuthSessionService._();

  static const String _accessTokenKey = 'access_token';
  static const String _userProfileKey = 'google_user_profile';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  final http.Client _client;

  Future<bool> exchangeGoogleIdToken(String idToken) async {
    try {
      final Uri uri = Uri.parse(
        'http://localhost:8080/api/auth/google',
      );

      final response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'idToken': idToken,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body);

        await _storage.write(
          key: _userProfileKey,
          value: jsonEncode(data),
        );

        final String? appToken =
            data['accessToken'] as String?;

        if (appToken != null && appToken.isNotEmpty) {
          await _storage.write(
            key: _accessTokenKey,
            value: appToken,
          );
        }

        return true;
      }

      debugPrint(
        'Backend authentication failed: ${response.statusCode}',
      );

      return false;
    } catch (e) {
      debugPrint('Session error: $e');
      return false;
    }
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  Future<Map<String, dynamic>?> getSavedUserProfile() async {
    final String? raw =
        await _storage.read(key: _userProfileKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userProfileKey);
  }
}