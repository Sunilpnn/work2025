import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:openapi/openapi.dart';

class GoogleAuthApiClient {
  GoogleAuthApiClient({Openapi? openapi})
      : _openapi = openapi ?? Openapi(basePathOverride: 'http://localhost:8080');

  final Openapi _openapi;

  Future<Response<Object?>> sendGoogleIdToken(String idToken) {
    final GoogleAuthControllerApi api = _openapi.getGoogleAuthControllerApi();
    final body = MapBuilder<String, String>({'idToken': idToken}).build();

    debugPrint('Sending POST /api/auth/google to ${_openapi.dio.options.baseUrl}');
    return api.authenticateWithGoogle(requestBody: body);
  }
}