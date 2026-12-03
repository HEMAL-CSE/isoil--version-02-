import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminApiService {
  static const String baseUrl = 'https://isoilbd.com';

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final rawToken = prefs.getString('token')?.trim();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (rawToken != null && rawToken.isNotEmpty) {
      headers['Authorization'] = rawToken.startsWith('Bearer ')
          ? rawToken
          : 'Bearer $rawToken';
    }
    return headers;
  }

  static dynamic _unwrapResponse(http.Response response, String endpoint) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == false) {
          throw Exception(decoded['message'] ?? 'Request failed at $endpoint');
        }
        return decoded.containsKey('data') ? decoded['data'] : decoded;
      }
      return decoded;
    } else if (response.statusCode == 401) {
      throw Exception('অননুমোদিত অ্যাক্সেস (401)। অনুগ্রহ করে আবার লগইন করুন।');
    } else if (response.statusCode == 403) {
      throw Exception('এই কাজের জন্য অ্যাডমিন অনুমতি প্রয়োজন (403)।');
    } else if (response.statusCode == 404) {
      throw Exception('API এন্ডপয়েন্ট পাওয়া যায়নি: $endpoint');
    } else {
      throw Exception(
        'সার্ভার ত্রুটি (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// GET /api/admin/stats
  static Future<Map<String, dynamic>> getAdminStats() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/stats'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/stats');
    if (data is Map<String, dynamic>) {
      return data;
    }
    return {};
  }

  /// GET /api/admin/users?role=FARMER|ADVISER|ADMIN&approved=true|false
  static Future<List<Map<String, dynamic>>> getUsers({
    String? role,
    bool? approved,
  }) async {
    final headers = await _getHeaders();
    final queryParams = <String, String>{};
    if (role != null) queryParams['role'] = role;
    if (approved != null) queryParams['approved'] = approved.toString();

    final uri = Uri.parse('$baseUrl/api/admin/users').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final response = await http.get(uri, headers: headers);
    final data = _unwrapResponse(response, '/api/admin/users');
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  /// GET /api/admin/users/{id}
  static Future<Map<String, dynamic>> getUserById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/users/$id'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/users/$id');
    return data is Map<String, dynamic> ? data : {};
  }

  /// PUT /api/admin/users/{id}/approve
  static Future<Map<String, dynamic>> approveUser(int id) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/api/admin/users/$id/approve'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/users/$id/approve');
    return data is Map<String, dynamic> ? data : {};
  }

  /// PUT /api/admin/users/{id}/revoke
  static Future<Map<String, dynamic>> revokeUser(int id) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/api/admin/users/$id/revoke'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/users/$id/revoke');
    return data is Map<String, dynamic> ? data : {};
  }

  /// PUT /api/admin/users/{id}/reset-password
  static Future<Map<String, dynamic>> resetUserPassword(int id) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/api/admin/users/$id/reset-password'),
      headers: headers,
    );
    final data =
        _unwrapResponse(response, '/api/admin/users/$id/reset-password');
    return data is Map<String, dynamic> ? data : {};
  }

  /// DELETE /api/admin/users/{id}
  static Future<void> deleteUser(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/api/admin/users/$id'),
      headers: headers,
    );
    _unwrapResponse(response, '/api/admin/users/$id');
  }

  /// GET /api/admin/advisers/{id}
  static Future<Map<String, dynamic>> getAdviserDetail(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/advisers/$id'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/advisers/$id');
    return data is Map<String, dynamic> ? data : {};
  }

  /// GET /api/admin/soil-nodes
  static Future<List<Map<String, dynamic>>> getSoilNodes() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/soil-nodes'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/soil-nodes');
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  /// GET /api/admin/contact-messages
  static Future<List<Map<String, dynamic>>> getContactMessages() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/contact-messages'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/admin/contact-messages');
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  /// GET /api/admin/contact-messages/unread-count
  static Future<int> getUnreadContactCount() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/contact-messages/unread-count'),
      headers: headers,
    );
    final data = _unwrapResponse(
      response,
      '/api/admin/contact-messages/unread-count',
    );
    if (data is Map<String, dynamic>) {
      final firstVal = data.values.isNotEmpty ? data.values.first : 0;
      if (firstVal is num) return firstVal.toInt();
    }
    return 0;
  }

  /// GET /api/users/me
  static Future<Map<String, dynamic>> getMyProfile() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me'),
      headers: headers,
    );
    final data = _unwrapResponse(response, '/api/users/me');
    return data is Map<String, dynamic> ? data : {};
  }
}
