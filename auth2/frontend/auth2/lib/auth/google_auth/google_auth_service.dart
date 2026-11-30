import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'google_auth_api_client.dart';
import 'google_auth_config.dart';
import 'google_auth_model.dart';

class GoogleAuthService {
  GoogleAuthService({GoogleAuthApiClient? apiClient})
      : _apiClient = apiClient ?? GoogleAuthApiClient();

  // Google Sign-In singleton.
  static final GoogleSignIn _googleSignIn =
      GoogleSignIn.instance;

  // Shared initialization Future.
  // Prevents multiple initialization calls.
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
      // Flutter Web initialization.
      await _googleSignIn.initialize(
        clientId: GoogleAuthConfig.webClientId,
      );
    } else {
      // Android / Native initialization.
      await _googleSignIn.initialize(
        serverClientId: GoogleAuthConfig.serverClientId,
      );
    }

    debugPrint('Google Sign-In initialized successfully');
  }

  // --------------------------------------------------
  // 2. AUTHENTICATION EVENTS
  // --------------------------------------------------

  Stream<GoogleSignInAuthenticationEvent>
      get authenticationEvents {
    return _googleSignIn.authenticationEvents;
  }

  // --------------------------------------------------
  // 3. CONVERT GOOGLE ACCOUNT TO APPLICATION MODEL
  // --------------------------------------------------

  GoogleAuthModel accountToModel(
    GoogleSignInAccount account,
  ) {
    final authentication = account.authentication;

    final String? idToken = authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google ID Token is null or empty');
    }

    return GoogleAuthModel(
      id: account.id,
      email: account.email,
      name: account.displayName ?? '',
      photoUrl: account.photoUrl,
      idToken: idToken,
    );
  }

  // --------------------------------------------------
  // 4. SYNCHRONIZE GOOGLE ACCOUNT WITH SPRING BOOT
  // --------------------------------------------------

  Future<void> syncAccountWithBackend(
    GoogleSignInAccount account,
  ) async {
    try {
      final GoogleAuthModel user = accountToModel(account);

      final String idToken = user.idToken!;

      debugPrint(
        'Sending Google authentication to backend...',
      );

      final response =
          await _apiClient.sendGoogleIdToken(idToken);

      debugPrint(
        'Backend authentication response: '
        '${response.statusCode}',
      );

    } on DioException catch (e) {
      debugPrint(
        'Backend API error: '
        'Status: ${e.response?.statusCode}, '
        'Message: ${e.message}',
      );

    } catch (e) {
      debugPrint('Backend synchronization error: $e');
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

      // Authenticate with Google.
      final GoogleSignInAccount account =
          await _googleSignIn.authenticate();

      // Convert account to application model.
      final GoogleAuthModel user =
          accountToModel(account);

      debugPrint('Google Login Successful');
      debugPrint('Name: ${user.name}');
      debugPrint('Email: ${user.email}');

      // Synchronize with Spring Boot.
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

      debugPrint('Google Sign-Out Successful');

    } catch (e) {
      debugPrint('Google Sign-Out Error: $e');
      rethrow;
    }
  }
}