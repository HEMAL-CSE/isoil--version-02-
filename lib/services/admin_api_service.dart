import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:krishimanage/models/admin_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminApiService {
  static const String baseUrl = 'https://www.isoilbd.com';
  static const Duration _timeout = Duration(seconds: 20);

  // ---------------------------------------------------------------------------
  // Auth Headers & Response Handling
  // ---------------------------------------------------------------------------

  static Future<Map<String, String>> _getHeaders({bool requireAuth = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final rawToken = prefs.getString('token')?.trim();

    if (requireAuth && (rawToken == null || rawToken.isEmpty)) {
      throw const AdminApiException(
        'লগইন সেশন পাওয়া যায়নি (401)। অনুগ্রহ করে আবার লগইন করুন।',
        statusCode: 401,
      );
    }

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

  static Future<http.Response> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      return await requestFn().timeout(_timeout);
    } on TimeoutException {
      throw const AdminApiException(
        'সার্ভার থেকে উত্তর আসতে বেশি সময় লাগছে। পরে আবার চেষ্টা করুন।',
      );
    } on http.ClientException catch (e) {
      throw AdminApiException('নেটওয়ার্ক ত্রুটি: ${e.message}');
    }
  }

  static dynamic _unwrapResponse(http.Response response, String endpoint) {
    dynamic decoded;
    if (response.body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded == null) return null;
      if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == false) {
          throw _buildException(response.statusCode, decoded, endpoint);
        }
        return decoded.containsKey('data') ? decoded['data'] : decoded;
      }
      return decoded;
    }

    throw _buildException(response.statusCode, decoded, endpoint);
  }

  static AdminApiException _buildException(
    int statusCode,
    dynamic decoded,
    String endpoint,
  ) {
    String message;
    final fieldErrors = <String, String>{};

    if (decoded is Map<String, dynamic>) {
      final rawMsg = decoded['message']?.toString().trim();
      message = (rawMsg != null && rawMsg.isNotEmpty)
          ? rawMsg
          : _defaultStatusMessage(statusCode, endpoint);
      final rawErrors = decoded['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value != null) {
            fieldErrors[key.toString()] = value.toString();
          }
        });
      }
    } else {
      message = _defaultStatusMessage(statusCode, endpoint);
    }

    return AdminApiException(
      message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  static String _defaultStatusMessage(int statusCode, String endpoint) {
    switch (statusCode) {
      case 401:
        return 'অননুমোদিত অ্যাক্সেস (401)। অনুগ্রহ করে আবার লগইন করুন।';
      case 403:
        return 'এই কাজের জন্য অ্যাডমিন অনুমতি প্রয়োজন (403)।';
      case 404:
        return 'API এন্ডপয়েন্ট বা তথ্য পাওয়া যায়নি (404): $endpoint';
      default:
        return 'সার্ভার ত্রুটি ($statusCode): $endpoint';
    }
  }

  /// Client-side search & pagination helper for list endpoints.
  static PagedResult<T> paginateAndFilter<T>({
    required List<T> items,
    String? query,
    bool Function(T item, String lowerQuery)? matchesQuery,
    int page = 1,
    int pageSize = 20,
  }) {
    final trimmedQuery = query?.trim().toLowerCase() ?? '';
    final filtered = (trimmedQuery.isEmpty || matchesQuery == null)
        ? items
        : items.where((item) => matchesQuery(item, trimmedQuery)).toList();

    final safePageSize = pageSize < 1 ? 20 : pageSize;
    final totalItems = filtered.length;
    final totalPages = totalItems == 0
        ? 1
        : (totalItems / safePageSize).ceil();
    final safePage = page.clamp(1, totalPages);
    final start = (safePage - 1) * safePageSize;
    final end = (start + safePageSize).clamp(0, totalItems);

    return PagedResult<T>(
      items: start >= totalItems ? <T>[] : filtered.sublist(start, end),
      page: safePage,
      pageSize: safePageSize,
      totalItems: totalItems,
      totalPages: totalPages,
    );
  }

  // ---------------------------------------------------------------------------
  // Typed Endpoints (Recommended)
  // ---------------------------------------------------------------------------

  /// GET /api/admin/stats
  static Future<AdminStats> fetchStats() async {
    final data = await getAdminStats();
    return AdminStats.fromJson(data);
  }

  /// GET /api/admin/users?role=FARMER|ADVISER|ADMIN&approved=true|false
  static Future<List<AdminUser>> fetchUsers({
    String? role,
    bool? approved,
    String? search,
  }) async {
    final list = await getUsers(role: role, approved: approved);
    final users = list.map(AdminUser.fromJson).toList();
    final q = search?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return users;
    return users.where((u) {
      return u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          (u.phoneNumber?.toLowerCase().contains(q) ?? false) ||
          (u.district?.toLowerCase().contains(q) ?? false) ||
          (u.upazila?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  /// Paginated + filtered wrapper over GET /api/admin/users
  static Future<PagedResult<AdminUser>> fetchUsersPaged({
    String? role,
    bool? approved,
    String? search,
    int page = 1,
    int pageSize = 20,
  }) async {
    final users = await fetchUsers(role: role, approved: approved);
    return paginateAndFilter<AdminUser>(
      items: users,
      query: search,
      matchesQuery: (u, q) =>
          u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          (u.phoneNumber?.toLowerCase().contains(q) ?? false) ||
          (u.district?.toLowerCase().contains(q) ?? false),
      page: page,
      pageSize: pageSize,
    );
  }

  /// POST /api/admin/users
  static Future<AdminUser> createUser(AdminCreateUserRequest request) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.post(
        Uri.parse('$baseUrl/api/admin/users'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/users');
    return AdminUser.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// GET /api/admin/users/{id}
  static Future<AdminUser> fetchUserById(int id) async {
    final data = await getUserById(id);
    return AdminUser.fromJson(data);
  }

  /// PUT /api/admin/users/{id}/approve
  static Future<AdminUser> approveUserTyped(int id) async {
    final data = await approveUser(id);
    return AdminUser.fromJson(data);
  }

  /// PUT /api/admin/users/{id}/revoke
  static Future<AdminUser> revokeUserTyped(int id) async {
    final data = await revokeUser(id);
    return AdminUser.fromJson(data);
  }

  /// PUT /api/admin/users/{id}/reset-password
  static Future<PasswordResetResult> resetUserPasswordTyped(int id) async {
    final data = await resetUserPassword(id);
    return PasswordResetResult.fromJson(data);
  }

  /// GET /api/admin/advisers/{id}
  static Future<AdviserDetail> fetchAdviserDetail(int id) async {
    final data = await getAdviserDetail(id);
    return AdviserDetail.fromJson(data);
  }

  /// GET /api/admin/soil-nodes
  static Future<List<AdminSoilNode>> fetchSoilNodes({String? search}) async {
    final list = await getSoilNodes();
    final nodes = list.map(AdminSoilNode.fromJson).toList();
    final q = search?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return nodes;
    return nodes.where((n) {
      return n.deviceId.toLowerCase().contains(q) ||
          (n.label?.toLowerCase().contains(q) ?? false) ||
          (n.landName?.toLowerCase().contains(q) ?? false) ||
          (n.ownerName?.toLowerCase().contains(q) ?? false) ||
          (n.ownerPhone?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  /// GET /api/admin/soil-nodes/{nodeId}
  static Future<AdminSoilNode> fetchSoilNodeById(int nodeId) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/soil-nodes/$nodeId'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/soil-nodes/$nodeId');
    return AdminSoilNode.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// GET /api/admin/contact-messages
  static Future<List<ContactMessage>> fetchContactMessages({
    bool? onlyUnread,
    String? search,
  }) async {
    final list = await getContactMessages();
    var messages = list.map(ContactMessage.fromJson).toList();
    if (onlyUnread == true) {
      messages = messages.where((m) => !m.read).toList();
    } else if (onlyUnread == false) {
      messages = messages.where((m) => m.read).toList();
    }
    final q = search?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return messages;
    return messages.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.subject.toLowerCase().contains(q) ||
          m.message.toLowerCase().contains(q);
    }).toList();
  }

  /// PUT /api/admin/contact-messages/{id}/read
  static Future<ContactMessage> markContactMessageRead(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/admin/contact-messages/$id/read'),
        headers: headers,
      ),
    );
    final data =
        _unwrapResponse(response, '/api/admin/contact-messages/$id/read');
    return ContactMessage.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// PUT /api/admin/contact-messages/{id}/unread
  static Future<ContactMessage> markContactMessageUnread(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/admin/contact-messages/$id/unread'),
        headers: headers,
      ),
    );
    final data =
        _unwrapResponse(response, '/api/admin/contact-messages/$id/unread');
    return ContactMessage.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// DELETE /api/admin/contact-messages/{id}
  static Future<void> deleteContactMessage(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.delete(
        Uri.parse('$baseUrl/api/admin/contact-messages/$id'),
        headers: headers,
      ),
    );
    _unwrapResponse(response, '/api/admin/contact-messages/$id');
  }

  /// GET /api/admin/news
  static Future<List<AdminNewsItem>> fetchAdminNews({
    bool? onlyActive,
    String? search,
  }) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/news'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/news');
    var items = data is List
        ? data
            .whereType<Map<String, dynamic>>()
            .map(AdminNewsItem.fromJson)
            .toList()
        : <AdminNewsItem>[];

    if (onlyActive != null) {
      items = items.where((n) => n.active == onlyActive).toList();
    }
    final q = search?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return items;
    return items.where((n) {
      return n.categoryBn.toLowerCase().contains(q) ||
          n.categoryEn.toLowerCase().contains(q) ||
          n.textBn.toLowerCase().contains(q) ||
          n.textEn.toLowerCase().contains(q);
    }).toList();
  }

  /// POST /api/admin/news
  static Future<AdminNewsItem> createNewsItem(AdminNewsRequest request) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.post(
        Uri.parse('$baseUrl/api/admin/news'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/news');
    return AdminNewsItem.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// PUT /api/admin/news/{id}
  static Future<AdminNewsItem> updateNewsItem(
    int id,
    AdminNewsRequest request,
  ) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/admin/news/$id'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/news/$id');
    return AdminNewsItem.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// DELETE /api/admin/news/{id}
  static Future<void> deleteNewsItem(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.delete(
        Uri.parse('$baseUrl/api/admin/news/$id'),
        headers: headers,
      ),
    );
    _unwrapResponse(response, '/api/admin/news/$id');
  }

  /// GET /api/users/me
  static Future<AdminUser> fetchMyProfile() async {
    final data = await getMyProfile();
    return AdminUser.fromJson(data);
  }

  /// PUT /api/users/me
  static Future<AdminUser> updateMyProfile(
    UpdateProfileRequest request,
  ) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/users/me'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
    );
    final data = _unwrapResponse(response, '/api/users/me');
    return AdminUser.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  /// PUT /api/users/me/details
  static Future<AdminUser> updateMyProfileDetails(
    UpdateProfileDetailsRequest request,
  ) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/users/me/details'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
    );
    final data = _unwrapResponse(response, '/api/users/me/details');
    return AdminUser.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  // ---------------------------------------------------------------------------
  // Raw Map/List Methods (Backward-Compatible with Existing Screens)
  // ---------------------------------------------------------------------------

  /// GET /api/admin/stats
  static Future<Map<String, dynamic>> getAdminStats() async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/stats'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/stats');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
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
    final response = await _send(() => http.get(uri, headers: headers));
    final data = _unwrapResponse(response, '/api/admin/users');
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// GET /api/admin/users/{id}
  static Future<Map<String, dynamic>> getUserById(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/users/$id'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/users/$id');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  /// PUT /api/admin/users/{id}/approve
  static Future<Map<String, dynamic>> approveUser(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/admin/users/$id/approve'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/users/$id/approve');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  /// PUT /api/admin/users/{id}/revoke
  static Future<Map<String, dynamic>> revokeUser(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/admin/users/$id/revoke'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/users/$id/revoke');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  /// PUT /api/admin/users/{id}/reset-password
  static Future<Map<String, dynamic>> resetUserPassword(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.put(
        Uri.parse('$baseUrl/api/admin/users/$id/reset-password'),
        headers: headers,
      ),
    );
    final data =
        _unwrapResponse(response, '/api/admin/users/$id/reset-password');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  /// DELETE /api/admin/users/{id}
  static Future<void> deleteUser(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.delete(
        Uri.parse('$baseUrl/api/admin/users/$id'),
        headers: headers,
      ),
    );
    _unwrapResponse(response, '/api/admin/users/$id');
  }

  /// GET /api/admin/advisers/{id}
  static Future<Map<String, dynamic>> getAdviserDetail(int id) async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/advisers/$id'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/advisers/$id');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  /// GET /api/admin/soil-nodes
  static Future<List<Map<String, dynamic>>> getSoilNodes() async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/soil-nodes'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/soil-nodes');
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// GET /api/admin/contact-messages
  static Future<List<Map<String, dynamic>>> getContactMessages() async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/contact-messages'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/admin/contact-messages');
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// GET /api/admin/contact-messages/unread-count
  static Future<int> getUnreadContactCount() async {
    final headers = await _getHeaders();
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/admin/contact-messages/unread-count'),
        headers: headers,
      ),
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
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/api/users/me'),
        headers: headers,
      ),
    );
    final data = _unwrapResponse(response, '/api/users/me');
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }
}
