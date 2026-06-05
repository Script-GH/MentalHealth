import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static const _tokenKey = 'auth_token';

  // ── Token management ──────────────────────────────────────────

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── HTTP helpers ──────────────────────────────────────────────

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static Map<String, dynamic> _parse(http.Response r) {
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode >= 400) {
      throw ApiException(body['detail']?.toString() ?? 'Unknown error', r.statusCode);
    }
    return body;
  }

  // ── Auth ──────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final r = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: await _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return _parse(r);
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _parse(r);
  }

  static Future<Map<String, dynamic>> getMe() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/auth/me'),
      headers: await _headers(auth: true),
    );
    return _parse(r);
  }

  // ── Questionnaire ─────────────────────────────────────────────

  static Future<Map<String, dynamic>> getQuestions() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/questionnaire/questions'),
      headers: await _headers(auth: true),
    );
    return _parse(r);
  }

  static Future<Map<String, dynamic>> submitQuestionnaire(Map<String, dynamic> responses) async {
    final r = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/questionnaire/submit'),
      headers: await _headers(auth: true),
      body: jsonEncode({'responses': responses}),
    );
    return _parse(r);
  }

  // ── Check-in ──────────────────────────────────────────────────

  static Future<Map<String, dynamic>> submitCheckIn({
    required int mood,
    required int energy,
    required int stress,
    required List<String> tags,
    required String notes,
  }) async {
    final r = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/checkin'),
      headers: await _headers(auth: true),
      body: jsonEncode({'mood': mood, 'energy': energy, 'stress': stress, 'tags': tags, 'notes': notes}),
    );
    return _parse(r);
  }

  // ── Analytics ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getAnalyticsSummary() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/analytics/summary'),
      headers: await _headers(auth: true),
    );
    return _parse(r);
  }

  static Future<Map<String, dynamic>> getCheckInHistory() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/analytics/history'),
      headers: await _headers(auth: true),
    );
    return _parse(r);
  }

  static Future<Map<String, dynamic>> getAnalyticsInsights() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/analytics/insights'),
      headers: await _headers(auth: true),
    );
    return _parse(r);
  }

  // ── Chat ──────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> sendMessage(String content) async {
    final r = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/message'),
      headers: await _headers(auth: true),
      body: jsonEncode({'content': content}),
    );
    return _parse(r);
  }

  static Future<Map<String, dynamic>> getChatHistory() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/history'),
      headers: await _headers(auth: true),
    );
    return _parse(r);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
