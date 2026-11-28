import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'google_auth_config.dart';
import 'google_auth_model.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static Future<void>? _initialization;

  // Initialize Google Sign-In only once.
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

  // Authentication events.
  Stream<GoogleSignInAuthenticationEvent> get authenticationEvents {
    return _googleSignIn.authenticationEvents;
  }

  // Convert Google account to application model.
  GoogleAuthModel accountToModel(GoogleSignInAccount account) {
    final authentication = account.authentication;

    final String? idToken = authentication.idToken;

    if (idToken == null) {
      throw Exception('Google ID Token is null');
    }

    return GoogleAuthModel(
      id: account.id,
      email: account.email,
      name: account.displayName ?? '',
      photoUrl: account.photoUrl,
      idToken: idToken,
    );
  }

  // Android / Native Sign-In.
  Future<GoogleAuthModel?> signIn() async {
    try {
      await initialize();

      if (!_googleSignIn.supportsAuthenticate()) {
        throw UnsupportedError(
          'Custom authenticate is not supported on Web. '
          'Use the Google Sign-In button instead.',
        );
      }

      final account = await _googleSignIn.authenticate();

      final user = accountToModel(account);

      debugPrint('Google Login Successful');
      debugPrint('Name: ${user.name}');
      debugPrint('Email: ${user.email}');

      return user;
    } catch (e) {
      debugPrint('Google Login Error: $e');
      return null;
    }
  }

  // Sign Out.
  Future<void> signOut() async {
    await initialize();

    await _googleSignIn.signOut();

    debugPrint('Google Sign-Out Successful');
  }
}