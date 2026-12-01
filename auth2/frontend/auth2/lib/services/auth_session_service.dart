import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSessionService {
  AuthSessionService._();

  static final AuthSessionService instance =
      AuthSessionService._();

  static const String _accessTokenKey = 'access_token';
  static const String _userProfileKey = 'google_user_profile';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  // Save backend JWT and user information.
  Future<void> saveSession(
    Map<String, dynamic> data,
  ) async {
    final String? token = data['token'] as String?;

    if (token == null || token.isEmpty) {
      throw Exception('Backend JWT not found in response');
    }

    await _storage.write(
      key: _accessTokenKey,
      value: token,
    );

    await _storage.write(
      key: _userProfileKey,
      value: jsonEncode(data),
    );

    debugPrint('Backend JWT saved successfully');
  }

  // Retrieve backend JWT.
  Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  // Retrieve user profile.
  Future<Map<String, dynamic>?> getSavedUserProfile() async {
    final String? raw =
        await _storage.read(key: _userProfileKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // Clear session.
  Future<void> clearSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userProfileKey);

    debugPrint('Session cleared');
  }
}