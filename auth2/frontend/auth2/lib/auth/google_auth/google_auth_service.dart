import 'package:built_value/json_object.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../services/auth_session_service.dart';
import 'google_auth_api_client.dart';
import 'google_auth_config.dart';
import 'google_auth_model.dart';

class GoogleAuthService {
  GoogleAuthService({
    GoogleAuthApiClient? apiClient,
    String baseUrl = 'http://localhost:8080',
  }) : _apiClient = apiClient ?? GoogleAuthApiClient(baseUrl: baseUrl);

  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _initialization;

  final GoogleAuthApiClient _apiClient;

  // --------------------------------------------------
  // 1. INITIALIZE GOOGLE SIGN-IN
  // --------------------------------------------------

  Future<void> initialize() async {
    _initialization ??= _initializeGoogle();

    try {
      await _initialization;
    } catch (e) {
      _initialization = null;
      debugPrint('Google initialization failed: $e');
      rethrow;
    }
  }

  Future<void> _initializeGoogle() async {
    if (kIsWeb) {
      await _googleSignIn.initialize(
        clientId: GoogleAuthConfig.webClientId,
      );
    } else {
      await _googleSignIn.initialize(
        serverClientId: GoogleAuthConfig.serverClientId,
      );
    }

    debugPrint('Google Sign-In initialized successfully');
  }

  // --------------------------------------------------
  // 2. AUTHENTICATION EVENTS
  // --------------------------------------------------

  Stream<GoogleSignInAuthenticationEvent> get authenticationEvents {
    return _googleSignIn.authenticationEvents;
  }

  // --------------------------------------------------
  // 3. CONVERT GOOGLE ACCOUNT TO APPLICATION MODEL
  // --------------------------------------------------

  GoogleAuthModel accountToModel(
    GoogleSignInAccount account, {
    String? overrideIdToken,
  }) {
    final String? token = (overrideIdToken != null && overrideIdToken.isNotEmpty)
        ? overrideIdToken
        : account.authentication.idToken;

    return GoogleAuthModel(
      id: account.id,
      email: account.email,
      name: account.displayName ?? '',
      photoUrl: account.photoUrl,
      idToken: token,
    );
  }

  // --------------------------------------------------
  // 4. SYNCHRONIZE GOOGLE ACCOUNT / ID TOKEN WITH SPRING BOOT
  // --------------------------------------------------

  Future<void> syncIdTokenIfPresent(String? idToken) async {
    if (idToken == null || idToken.trim().isEmpty) {
      debugPrint('Cannot sync with backend: idToken is null or empty');
      return;
    }

    await syncIdToken(idToken.trim());
  }

  Future<void> syncAccountWithBackend(
    GoogleSignInAccount account, {
    String? idToken,
  }) async {
    final GoogleAuthModel user = accountToModel(
      account,
      overrideIdToken: idToken,
    );
    final String? tokenToSend = user.idToken;

    if (tokenToSend == null || tokenToSend.isEmpty) {
      throw Exception('Google ID Token is null or empty');
    }

    await syncIdToken(tokenToSend);
  }

  Future<void> syncIdToken(String idToken) async {
    try {
      if (idToken.isEmpty) {
        throw Exception('Google ID Token is empty');
      }
      
      if(!idToken.isEmpty){
        debugPrint('id found: hey sunil');
      }

      debugPrint('Sending Google authentication to backend...');

      final response = await _apiClient.sendGoogleIdToken(idToken);
      final int? statusCode = response.statusCode;

      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw Exception('Backend authentication failed: $statusCode');
      }

      final Object? rawData = response.data;
      final JsonObject? responseData =
          rawData is JsonObject ? rawData : null;

      if (responseData == null || !responseData.isMap) {
        throw Exception('Invalid backend response');
      }

      final Map<dynamic, dynamic> json = responseData.asMap;
      final Object? rawToken = json['token'];
      final JsonObject? tokenValue =
          rawToken is JsonObject ? rawToken : null;

      if (tokenValue == null || !tokenValue.isString) {
        throw Exception('Backend JWT not found');
      }

      final String backendToken = tokenValue.asString;

      if (backendToken.isEmpty) {
        throw Exception('Backend JWT is empty');
      }

      final JsonObject? tokenTypeObj = json['tokenType'] is JsonObject
          ? json['tokenType'] as JsonObject
          : null;
      final JsonObject? userIdObj =
          json['userId'] is JsonObject ? json['userId'] as JsonObject : null;
      final JsonObject? emailObj =
          json['email'] is JsonObject ? json['email'] as JsonObject : null;
      final JsonObject? nameObj =
          json['name'] is JsonObject ? json['name'] as JsonObject : null;
      final JsonObject? pictureObj = json['picture'] is JsonObject
          ? json['picture'] as JsonObject
          : null;

      final Map<String, dynamic> sessionData = <String, dynamic>{
        'token': backendToken,
        'tokenType': tokenTypeObj?.asString ?? 'Bearer',
        'userId': userIdObj?.asNum,
        'email': emailObj?.asString,
        'name': nameObj?.asString,
        'picture': pictureObj?.asString,
      };

      await AuthSessionService.instance.saveSession(sessionData);

      debugPrint('Backend authentication successful');
      debugPrint('Backend JWT received: YES');
      debugPrint('Backend JWT saved successfully');
    } catch (e) {
      debugPrint('Backend synchronization failed: $e');
      rethrow;
    }
  }

  // --------------------------------------------------
  // 5. GOOGLE SIGN-IN (ANDROID / NATIVE)
  // --------------------------------------------------

  Future<GoogleAuthModel?> signIn() async {
    try {
      await initialize();

      if (!_googleSignIn.supportsAuthenticate()) {
        throw UnsupportedError(
          'Google authenticate is not supported on Web. '
          'Use the Google Sign-In button instead.',
        );
      }

      final GoogleSignInAccount account = await _googleSignIn.authenticate();
      final GoogleAuthModel user = accountToModel(account);

      debugPrint('Google Login Successful im auth service');
      debugPrint('Name: ${user.name}');
      debugPrint('Email: ${user.email}');

      await syncAccountWithBackend(account);

      return user;
    } catch (e) {
      debugPrint('Google Login Error: $e');
      return null;
    }
  }

  // --------------------------------------------------
  // 6. SIGN OUT
  // --------------------------------------------------

  Future<void> signOut() async {
    try {
      await initialize();
      await _googleSignIn.signOut();
      debugPrint('Google Sign-Out Successful sunil sunil sunil; saunils sunil {google auth service} ');
    } catch (e) {
      debugPrint('Google Sign-Out Error: $e');
      rethrow;
    }
  }
}