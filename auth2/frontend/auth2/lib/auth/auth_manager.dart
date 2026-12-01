import 'package:flutter/foundation.dart';

import 'google_auth/google_auth_model.dart';
import 'google_auth/google_auth_service.dart';

class AuthManager extends ChangeNotifier {
  final GoogleAuthService _googleAuthService = GoogleAuthService();

  GoogleAuthModel? _currentUser;
  bool _isLoading = false;

  GoogleAuthModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  void setAuthenticatedUser(GoogleAuthModel? user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (!kIsWeb) {
        await _googleAuthService.signOut();
      }
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}