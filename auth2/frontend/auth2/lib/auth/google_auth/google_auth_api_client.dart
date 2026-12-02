import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:openapi/src/api/google_auth_controller_api.dart';
import 'package:openapi/src/model/google_login_request.dart';
import 'package:openapi/src/serializers.dart';

class GoogleAuthApiClient {
  GoogleAuthApiClient({
    Dio? dio,
    Serializers? serializers,
    String baseUrl = 'http://localhost:8080',
  })  : _serializers = serializers ?? standardSerializers,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
              ),
            ) {
    _api = GoogleAuthControllerApi(_dio, _serializers);
  }

  final Dio _dio;
  final Serializers _serializers;
  late final GoogleAuthControllerApi _api;

  /// Sends Google ID token to the Spring Boot backend.
  Future<Response<JsonObject>> sendGoogleIdToken(String idToken) async {
    final GoogleLoginRequest request = GoogleLoginRequest(
      (b) => b..idToken = idToken,
    );

    final String activeBaseUrl = _dio.options.baseUrl;

    debugPrint('======================================');
    debugPrint('Google Authentication API Request');
    debugPrint('POST /api/auth/google');
    debugPrint('Backend URL: $activeBaseUrl');
    debugPrint('ID Token received: ${idToken.isNotEmpty}');
    debugPrint('======================================');

    try {

      final Response<JsonObject> response = await _api.googleLogin(
        googleLoginRequest: request,
        
      );

      debugPrint('Google login successful.');
      debugPrint('Backend status: ${response.statusCode}');
      debugPrint('Backend response: ${response.data}');

      return response;
    } on DioException catch (e) {
      debugPrint('Google login API failed.');
      debugPrint('Request URL: ${e.requestOptions.uri}');
      debugPrint('HTTP Method: ${e.requestOptions.method}');
      debugPrint('Dio Error Type: ${e.type}');
      debugPrint('Error Message: ${e.message}');
      debugPrint('Response Status: ${e.response?.statusCode}');
      debugPrint('Response Data: ${e.response?.data}');

      rethrow;
    } catch (e, stackTrace) {
      debugPrint('Unexpected Google authentication error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }
}