import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../storage/token_storage.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  static const String baseUrl = 'http://localhost:8000/api';
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = _handleResponse(response);
      await _tokenStorage.saveTokens(
        accessToken: data['access'] as String,
        refreshToken: data['refresh'] as String,
        userJson: jsonEncode(data['user']),
      );
      return data;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Registration failed: $e');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = _handleResponse(response);
      await _tokenStorage.saveTokens(
        accessToken: data['access'] as String,
        refreshToken: data['refresh'] as String,
        userJson: jsonEncode(data['user']),
      );
      return data;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Login failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken != null) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refresh': refreshToken}),
        ).timeout(const Duration(seconds: 10));
      }
    } catch (e) {
      // Ignore logout errors
    } finally {
      await _tokenStorage.clear();
    }
  }

  Future<Map<String, dynamic>> refreshAccessToken() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) {
        throw AuthException('No refresh token available');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/auth/token/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      ).timeout(const Duration(seconds: 15));

      final data = _handleResponse(response);
      final newAccessToken = data['access'] as String;
      await _tokenStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: refreshToken,
        userJson: (await _tokenStorage.getUserJson()) ?? '{}',
      );
      return data;
    } on AuthException {
      await _tokenStorage.clear();
      rethrow;
    } catch (e) {
      await _tokenStorage.clear();
      throw AuthException('Token refresh failed: $e');
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken == null) return null;

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 401) {
        await _tokenStorage.clear();
        return null;
      }

      final data = _handleResponse(response);
      return User.fromJson(data['data'] as Map<String, dynamic>);
    } on AuthException {
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken == null) {
        throw AuthException('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/auth/change-password/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      ).timeout(const Duration(seconds: 15));

      _handleResponse(response);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Password change failed: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    return await _tokenStorage.hasTokens();
  }

  Future<void> clearTokens() async {
    await _tokenStorage.clear();
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    String message = 'Request failed';
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      message = data['message'] ?? message;
    } on FormatException {
      message = response.body.isNotEmpty ? response.body : message;
    }
    throw AuthException(message);
  }
}
