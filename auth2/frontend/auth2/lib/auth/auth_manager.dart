import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'google_auth/google_auth_service.dart';
import 'google_auth/google_auth_model.dart';

class AuthManager extends ChangeNotifier {
  final GoogleAuthService _googleAuthService = GoogleAuthService();

  GoogleAuthModel? _currentUser;

  bool _isLoading = false;
  bool _isInitialized = false;

  StreamSubscription<GoogleSignInAuthenticationEvent>?
      _authSubscription;

  GoogleAuthModel? get currentUser => _currentUser;

  bool get isLoading => _isLoading;

  bool get isLoggedIn => _currentUser != null;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await _googleAuthService.initialize();

    _authSubscription =
        _googleAuthService.authenticationEvents.listen(
      (event) {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          try {
            _currentUser =
                _googleAuthService.accountToModel(event.user);

            debugPrint('User authenticated: ${_currentUser!.email}');
          } catch (e) {
            debugPrint('User model error: $e');
          }
        } else if (event is GoogleSignInAuthenticationEventSignOut) {
          _currentUser = null;
        }

        notifyListeners();
      },
      onError: (error) {
        debugPrint('Authentication stream error: $error');
      },
    );

    _isInitialized = true;
  }

  Future<GoogleAuthModel?> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      await initialize();

      if (kIsWeb) {
        debugPrint(
          'On Web, use the official Google Sign-In button.',
        );
        return null;
      }

      _currentUser = await _googleAuthService.signIn();

      return _currentUser;
    } catch (e) {
      debugPrint('Authentication error: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _googleAuthService.signOut();
      _currentUser = null;
    } catch (e) {
      debugPrint('Sign out error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}