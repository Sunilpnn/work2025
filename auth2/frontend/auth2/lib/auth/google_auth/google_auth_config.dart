import 'package:auth2/auth/google_auth/google_auth_api_client.dart';
import 'package:flutter/foundation.dart';

class GoogleAuthConfig {
  static const String webClientId =
      '875947536680-e04c173hf9hqmimhsndq6pdp72p6e5e5.apps.googleusercontent.com';

  static const String serverClientId = webClientId;
}

Future<void> handleGoogleIdToken(
  String? idToken,
  GoogleAuthApiClient apiClient,
) async {
  if (idToken == null || idToken.isEmpty) {
    debugPrint('No Google ID token received.');
    return;
  }

  final response = await apiClient.sendGoogleIdToken(idToken);
  debugPrint('Backend response status: ${response.statusCode}');
}