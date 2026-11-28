import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  // OAuth2 Authorization Server
  static const String authBaseUrl = 'http://localhost:8080';

  // Spring Boot REST API
  static const String apiBaseUrl = 'http://localhost:8081';

  final http.Client _client;

  ApiService({http.Client? client})
      : _client = client ?? http.Client();

  // ==========================================
  // GET USER INFORMATION
  // ==========================================

  Future<Map<String, dynamic>> getUserInfo(
    String accessToken,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$authBaseUrl/userinfo'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body)
            as Map<String, dynamic>;
      }

      throw Exception(
        'UserInfo Error: ${response.statusCode} ${response.body}',
      );

    } catch (e) {
      throw Exception('UserInfo Request Failed: $e');
    }
  }

  // ==========================================
  // GENERIC GET REQUEST
  // ==========================================

  Future<dynamic> get(
    String endpoint, {
    String? accessToken,
  }) async {
    try {
      final headers = <String, String>{
        'Accept': 'application/json',
      };

      if (accessToken != null) {
        headers['Authorization'] = 'Bearer $accessToken';
      }

      final response = await _client.get(
        Uri.parse('$apiBaseUrl$endpoint'),
        headers: headers,
      );

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {

        if (response.body.isEmpty) return null;

        return jsonDecode(response.body);
      }

      throw Exception(
        'GET Error: ${response.statusCode} ${response.body}',
      );

    } catch (e) {
      throw Exception('GET Request Failed: $e');
    }
  }

  // ==========================================
  // GENERIC POST REQUEST
  // ==========================================

  Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> body,
    String? accessToken,
  }) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (accessToken != null) {
        headers['Authorization'] = 'Bearer $accessToken';
      }

      final response = await _client.post(
        Uri.parse('$apiBaseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {

        if (response.body.isEmpty) return null;

        return jsonDecode(response.body);
      }

      throw Exception(
        'POST Error: ${response.statusCode} ${response.body}',
      );

    } catch (e) {
      throw Exception('POST Request Failed: $e');
    }
  }

  // ==========================================
  // DISPOSE HTTP CLIENT
  // ==========================================

  void dispose() {
    _client.close();
  }
}