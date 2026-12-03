import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  AuthApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  @override
  String toString() {
    if (fieldErrors.isNotEmpty) {
      return '$message (${fieldErrors.values.join(', ')})';
    }
    return message;
  }
}

class AuthApiService {
  static const String baseUrl = 'https://isoilbd.com';

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// POST /api/auth/login
  /// Request: { "identifier": "<email or phone>", "password": "<password>" }
  /// Response: ApiResponse<AuthResponse>
  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'identifier': identifier.trim(),
        'password': password,
      }),
    );

    final data = _unwrapAuthResponse(response);
    return data;
  }

  /// POST /api/auth/register
  /// Request: RegisterRequest
  /// Response: ApiResponse<AuthResponse>
  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> payload,
  ) async {
    // Strip null or empty optional string values so backend @Pattern/@Size
    // validators only run on provided fields.
    final cleanPayload = <String, dynamic>{};
    payload.forEach((key, value) {
      if (value == null) return;
      if (value is String && value.trim().isEmpty) return;
      cleanPayload[key] = value is String ? value.trim() : value;
    });

    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: _jsonHeaders,
      body: jsonEncode(cleanPayload),
    );

    final data = _unwrapAuthResponse(response);
    return data;
  }

  /// GET /api/users/me
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token')?.trim();
    if (token == null || token.isEmpty) {
      throw AuthApiException('সেশন পাওয়া যায়নি। আবার লগইন করুন।', statusCode: 401);
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me'),
      headers: {
        ..._jsonHeaders,
        'Authorization': token.startsWith('Bearer ') ? token : 'Bearer $token',
      },
    );

    final decoded = _decodeBody(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == false) {
          throw AuthApiException(
            decoded['message']?.toString() ?? 'প্রোফাইল লোড ব্যর্থ হয়েছে',
            statusCode: response.statusCode,
          );
        }
        final data = decoded['data'];
        if (data is Map<String, dynamic>) return data;
        return decoded;
      }
    }
    throw _buildError(response, decoded, 'প্রোফাইল লোড করতে সমস্যা হয়েছে');
  }

  /// Persist AuthResponse (accessToken + user) to SharedPreferences
  /// matching both the web client and existing Flutter pages.
  static Future<void> saveSession(Map<String, dynamic> authData) async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = authData['accessToken']?.toString() ?? '';
    final expiresInMs = authData['expiresInMs'];
    final user = authData['user'];

    if (accessToken.isNotEmpty) {
      await prefs.setString('token', accessToken);
    }

    await prefs.setInt('login_at_ms', DateTime.now().millisecondsSinceEpoch);
    if (expiresInMs is num) {
      await prefs.setInt('expires_in_ms', expiresInMs.toInt());
    }

    if (user is Map<String, dynamic>) {
      await prefs.setString('user', jsonEncode(user));
      final userId = user['id']?.toString();
      final role = user['role']?.toString().toLowerCase() ?? '';
      final approved = user['approved'] == true;

      await prefs.setBool('approved', approved);
      if (userId != null && userId.isNotEmpty) {
        await prefs.setString('user_id', userId);
        if (role == 'farmer') {
          await prefs.setString('farmer_id', userId);
        } else if (role == 'adviser') {
          await prefs.setString('adviser_id', userId);
        }
      }
      if (role.isNotEmpty) {
        await prefs.setString('role', role);
      }
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      'token',
      'role',
      'user_id',
      'farmer_id',
      'adviser_id',
      'approved',
      'user',
      'expires_in_ms',
      'login_at_ms',
    ]) {
      await prefs.remove(key);
    }
  }

  static Map<String, dynamic> _unwrapAuthResponse(http.Response response) {
    final decoded = _decodeBody(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == false) {
          throw _buildError(response, decoded, 'অনুরোধ সফল হয়নি');
        }
        final data = decoded['data'];
        if (data is Map<String, dynamic>) {
          return data;
        }
        return decoded;
      }
      throw AuthApiException('সার্ভার থেকে অপ্রত্যাশিত উত্তর এসেছে।');
    }

    throw _buildError(response, decoded, 'অনুরোধ ব্যর্থ হয়েছে');
  }

  static dynamic _decodeBody(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  static AuthApiException _buildError(
    http.Response response,
    dynamic decoded,
    String fallbackMessage,
  ) {
    String message = fallbackMessage;
    final fieldErrors = <String, String>{};

    if (decoded is Map<String, dynamic>) {
      if (decoded['message'] != null &&
          decoded['message'].toString().trim().isNotEmpty) {
        message = decoded['message'].toString();
      }
      final rawErrors = decoded['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value != null) {
            fieldErrors[key.toString()] = value.toString();
          }
        });
      }
    } else if (response.statusCode == 401) {
      message = 'ইমেইল/মোবাইল নম্বর অথবা পাসওয়ার্ড সঠিক নয়।';
    } else if (response.statusCode == 403) {
      message = 'আপনার অ্যাকাউন্টটি এখনো অনুমোদিত হয়নি।';
    }

    return AuthApiException(
      message,
      statusCode: response.statusCode,
      fieldErrors: fieldErrors,
    );
  }
}
