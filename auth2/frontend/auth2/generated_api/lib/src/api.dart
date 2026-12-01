import 'package:built_value/json_object.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:openapi/openapi.dart';

class GoogleAuthApiClient {
  GoogleAuthApiClient({
    Openapi? openapi,
    String? baseUrl,
  }) : _openapi = openapi ??
            Openapi(
              basePathOverride: baseUrl ?? Openapi.basePath,
            );

  final Openapi _openapi;

  Future<Response<Object?>> sendGoogleIdToken(String idToken) async {
    final GoogleAuthControllerApi api = _openapi.getGoogleAuthControllerApi();
    final GoogleLoginRequest request = GoogleLoginRequest(
      (GoogleLoginRequestBuilder b) => b..idToken = idToken,
    );

    final String activeBaseUrl = _openapi.dio.options.baseUrl.isNotEmpty
        ? _openapi.dio.options.baseUrl
        : Openapi.basePath;

    debugPrint('Sending POST /api/auth/google to $activeBaseUrl');

    try {
      final Response<JsonObject> response = await api.googleLogin(
        googleLoginRequest: request,
      );

      debugPrint('Backend status: ${response.statusCode}');
      return Response<Object?>(
        data: response.data,
        headers: response.headers,
        isRedirect: response.isRedirect,
        requestOptions: response.requestOptions,
        redirects: response.redirects,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        extra: response.extra,
      );
    } on DioException catch (e) {
      debugPrint('Request URL: ${e.requestOptions.uri}');
      debugPrint('Dio Error Type: ${e.type}, Message: ${e.message}');
      debugPrint(
        'Response Status: ${e.response?.statusCode}, Data: ${e.response?.data}',
      );
      rethrow;
    }
  }
}