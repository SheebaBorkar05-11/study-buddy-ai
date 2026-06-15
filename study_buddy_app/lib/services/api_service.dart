import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:io';

class ApiService {
  // Change this to your Railway URL when deployed
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  // ── Auth header helper ──────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ── POST helper ─────────────────────────────────────────
  static Future<Map<String, dynamic>> _post(
    String endpoint, Map<String, dynamic> body) async {
  try {
    print('📤 POST $baseUrl$endpoint');
    print('📦 Body: ${jsonEncode(body)}');

    final res = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 15));

    print('📥 Response ${res.statusCode}: ${res.body}');
    return jsonDecode(res.body);

  } on TimeoutException {
    return {'error': 'Request timed out. Is the server running?'};
  } on SocketException {
    return {'error': 'Cannot connect to server. Make sure:\n1. Backend is running (node server.js)\n2. XAMPP MySQL is started'};
  } catch (e) {
    print('❌ API Error: $e');
    return {'error': 'Connection failed: $e'};
  }
}

  // ── GET helper ──────────────────────────────────────────
  static Future<Map<String, dynamic>> _get(String endpoint) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body);
    } catch (e) {
      return {'error': 'Connection failed.'};
    }
  }

  // ── Auth ────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) =>
      _post('/auth/login', {'email': email, 'password': password});

  // FIX: register method was missing entirely
  static Future<Map<String, dynamic>> register(String name, String email, String password) =>
      _post('/auth/register', {'name': name, 'email': email, 'password': password});

  // ── AI ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> chat(List<Map<String, String>> messages) =>
      _post('/ai/chat', {'messages': messages});

  static Future<Map<String, dynamic>> summarize(String text) =>
      _post('/ai/summarize', {'text': text});

  // ── Quiz ────────────────────────────────────────────────
  static Future<Map<String, dynamic>> generateQuiz(String notesText) async {
    final prefs = await SharedPreferences.getInstance();
    final user  = jsonDecode(prefs.getString('user') ?? '{}');
    return _post('/quiz/generate', {
      'notesText': notesText,
      'userId': user['id'] ?? 0,
      'subjectId': 1,
    });
  }

  // ── Notes ───────────────────────────────────────────────
  static Future<Map<String, dynamic>> saveNotes({
    required String title,
    required String content,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final user  = jsonDecode(prefs.getString('user') ?? '{}');
    return _post('/notes/save', {
      'userId': user['id'] ?? 0,
      'title': title,
      'content': content,
      'subjectId': 1,
    });
  }

  // ── Schedule ─────────────────────────────────────────────
  static Future<Map<String, dynamic>> generateSchedule({
    required List<Map<String, String>> subjects,
    required int hoursPerDay,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final user  = jsonDecode(prefs.getString('user') ?? '{}');
    return _post('/schedule/generate', {
      'subjects': subjects,
      'hoursPerDay': hoursPerDay,
      'userId': user['id'] ?? 0,
    });
  }
}