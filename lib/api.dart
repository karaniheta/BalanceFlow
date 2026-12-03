// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'demo/demo_backend.dart';
import 'demo/demo_config.dart';

class ApiEndpoints {
  static const register = '/api/auth/register';
  static const login = '/api/auth/login';
  static const sendOtp = '/api/auth/send-otp';
  static const verifyOtp = '/api/auth/verify-otp';
  static const resetPassword = '/api/auth/reset-password';

  static const profile = '/api/profile';
  static const userProfile = '/api/users/profile';
  static const changePassword = '/api/users/change-password';

  static const groups = '/api/groups';
  static const myGroups = '/api/groups/my-groups';
  static String groupDetails(String groupId) => '/api/groups/$groupId';
  static String groupMembers(String groupId) => '/api/groups/$groupId/members';
  static String groupMember(String groupId, String userId) =>
      '/api/groups/$groupId/members/$userId';
  static String leaveGroup(String groupId) => '/api/groups/$groupId/leave';
  static String groupExpenses(String groupId) =>
      '/api/groups/$groupId/expenses';
  static String groupExpense(String groupId, String expenseId) =>
      '/api/groups/$groupId/expenses/$expenseId';
  static String groupBalances(String groupId) =>
      '/api/groups/$groupId/balances';
  static String groupSettlements(String groupId) =>
      '/api/groups/$groupId/settlements';
  static String settlementHistory(String groupId) =>
      '/api/groups/$groupId/settlements/history';
  static String groupActivities(String groupId) =>
      '/api/groups/$groupId/activities';

  static const dashboard = '/api/dashboard';
  static const dashboardStats = '/api/dashboard/stats';

  static String searchGroups(String query) =>
      '/api/search/groups?q=${Uri.encodeQueryComponent(query)}';
  static String searchUsers(String query) =>
      '/api/search/users?q=${Uri.encodeQueryComponent(query)}';

  static const notifications = '/api/notifications';
  static String notificationRead(String id) => '/api/notifications/$id/read';
  static const notificationsReadAll = '/api/notifications/read-all';
}

class Api {
  static const String baseUrl = 'https://balanceflow-backend.onrender.com';
  static const String _tokenKey = 'jwt_token';

  static Future<String?> getToken() async {
    if (DemoConfig.enabled) return DemoBackend.instance.getToken();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveToken(String token) async {
    if (DemoConfig.enabled) {
      DemoBackend.instance.saveToken(token);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> clearToken() async {
    if (DemoConfig.enabled) {
      DemoBackend.instance.clearToken();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<String?> getCurrentUserEmail() async {
    final token = await getToken();
    if (token == null) return null;
    final parts = token.split('.');
    if (parts.length < 2) return null;
    try {
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded['sub']?.toString();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decodeResponseBody(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }

  static Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    if (DemoConfig.enabled) {
      return DemoBackend.instance.handleRequest(method, endpoint, body: body);
    }

    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();
    final encodedBody = body == null ? null : jsonEncode(body);

    try {
      print('🟡 REQUEST $method $endpoint');
      if (body != null) print('🟡 BODY $encodedBody');

      late http.Response response;
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(uri, headers: headers, body: encodedBody);
          break;
        case 'PATCH':
          response = await http.patch(uri, headers: headers, body: encodedBody);
          break;
        case 'DELETE':
          response = await http.delete(
            uri,
            headers: headers,
            body: encodedBody,
          );
          break;
        case 'PUT':
          response = await http.put(uri, headers: headers, body: encodedBody);
          break;
        default:
          throw Exception('Unsupported request method: $method');
      }

      print('🟢 RESPONSE $method $endpoint ${response.statusCode}');
      print('🟢 BODY ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _decodeResponseBody(response.body);
      }

      throw Exception(response.body.isEmpty ? 'Request failed' : response.body);
    } catch (e) {
      print('🔴 ERROR $method $endpoint $e');
      rethrow;
    }
  }

  static Future<dynamic> getRequest(String endpoint) =>
      _request('GET', endpoint);

  static Future<dynamic> postRequest(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return _request('POST', endpoint, body: body);
  }

  static Future<dynamic> patchRequest(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return _request('PATCH', endpoint, body: body);
  }

  static Future<dynamic> deleteRequest(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return _request('DELETE', endpoint, body: body);
  }

  static Future<dynamic> putRequest(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return _request('PUT', endpoint, body: body);
  }



  // --- Generic Wrappers End ---
}
