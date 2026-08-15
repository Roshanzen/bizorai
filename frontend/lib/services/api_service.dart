import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/company.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() {
    if (errors != null && errors!.isNotEmpty) {
      return '$message: ${jsonEncode(errors)}';
    }
    return message;
  }
}

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health/'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException('Server returned ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Failed to connect to backend: $e');
    }
  }

  Future<Company> createCompany({
    required String name,
    String description = '',
    String industry = '',
    String targetCustomer = '',
    String businessModel = '',
    String goals = '',
    String? accessToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/companies/'),
        headers: _authHeaders(accessToken),
        body: jsonEncode({
          'name': name,
          'description': description,
          'industry': industry,
          'target_customer': targetCustomer,
          'business_model': businessModel,
          'goals': goals,
        }),
      ).timeout(const Duration(seconds: 10));

      _handleResponse(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return Company.fromJson(data['data']);
      }
      throw ApiException(data['message'] ?? 'Failed to create company', errors: data['errors']);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to create company: $e');
    }
  }

  Future<List<Company>> getCompanies({String? accessToken}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/companies/'),
        headers: _authHeaders(accessToken),
      ).timeout(const Duration(seconds: 10));

      _handleResponse(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true && data['data'] is List) {
        return (data['data'] as List)
            .map((item) => Company.fromJson(item))
            .toList();
      }
      throw ApiException(data['message'] ?? 'Failed to load companies');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to load companies: $e');
    }
  }

  Future<Company> getCompany(int id, {String? accessToken}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/companies/$id/'),
        headers: _authHeaders(accessToken),
      ).timeout(const Duration(seconds: 10));

      _handleResponse(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return Company.fromJson(data['data']);
      }
      throw ApiException(data['message'] ?? 'Failed to load company');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to load company: $e');
    }
  }

  Future<Company> updateCompany(int id, Map<String, dynamic> updates, {String? accessToken}) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/companies/$id/'),
        headers: _authHeaders(accessToken),
        body: jsonEncode(updates),
      ).timeout(const Duration(seconds: 10));

      _handleResponse(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return Company.fromJson(data['data']);
      }
      throw ApiException(data['message'] ?? 'Failed to update company', errors: data['errors']);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to update company: $e');
    }
  }

  Future<void> deleteCompany(int id, {String? accessToken}) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/companies/$id/'),
        headers: _authHeaders(accessToken),
      ).timeout(const Duration(seconds: 10));

      _handleResponse(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ApiException(data['message'] ?? 'Failed to delete company');
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to delete company: $e');
    }
  }

  Map<String, String> _authHeaders(String? accessToken) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (accessToken != null && accessToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $accessToken';
    }
    return headers;
  }

  void _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    String message = 'Request failed';
    Map<String, dynamic>? errors;
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      message = data['message'] ?? message;
      errors = data['errors'];
    } on FormatException {
      message = response.body.isNotEmpty ? response.body : message;
    }
    throw ApiException(message, statusCode: response.statusCode, errors: errors);
  }
}
