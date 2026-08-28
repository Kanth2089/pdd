import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chatbot_message.dart';
import '../../../../core/constants/api_config.dart';

/// StudyTime AI — Chatbot Service
/// Connects to the Python FastAPI AI engine (port 8001).
/// Manages session IDs per user.
class ChatbotService {
  static String get _baseUrl => ApiConfig.aiEngineUrl;
  static const Duration _timeout = Duration(seconds: 30);

  static final ChatbotService _instance = ChatbotService._internal();
  factory ChatbotService() => _instance;
  ChatbotService._internal();

  // Session ID cache: userId → sessionId
  final Map<int, String> _sessionIds = {};

  /// Get or create a session ID for the user.
  Future<String> getSessionId(int userId) async {
    if (_sessionIds.containsKey(userId)) {
      return _sessionIds[userId]!;
    }
    final prefs = await SharedPreferences.getInstance();
    final storedKey = 'chatbot_session_$userId';
    String? stored = prefs.getString(storedKey);
    if (stored == null) {
      stored = _generateSessionId(userId);
      await prefs.setString(storedKey, stored);
    }
    _sessionIds[userId] = stored;
    return stored;
  }

  String _generateSessionId(int userId) {
    final random = Random.secure();
    final values = List<int>.generate(8, (i) => random.nextInt(256));
    final hex = values.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return 'uid${userId}_$hex';
  }

  /// Send a message and get an AI response.
  Future<ChatbotMessage> sendMessage({
    required int userId,
    required String message,
  }) async {
    final sessionId = await getSessionId(userId);
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId':    userId,
          'sessionId': sessionId,
          'message':   message,
        }),
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return ChatbotMessage.fromApiResponse(data);
      } else {
        return ChatbotMessage.error(
          'Server returned an error (${response.statusCode}). Please try again.'
        );
      }
    } on Exception catch (e) {
      final isTimeout = e.toString().contains('TimeoutException');
      if (isTimeout) {
        return ChatbotMessage.error(
          '⏱️ The request timed out. Please check that the AI engine is running and try again.'
        );
      }
      return ChatbotMessage.error(
        '🔌 Cannot connect to the AI engine.\n\n'
        'Please make sure:\n'
        '1. The Python server is running (run start_ai_engine.bat)\n'
        '2. Port 8001 is not blocked\n\n'
        'Error: ${e.toString().split(':').first}'
      );
    }
  }

  /// Check if the AI engine is reachable.
  Future<bool> isEngineOnline() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/health'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Clear the session context (on logout or reset).
  Future<void> clearSession(int userId) async {
    final sessionId = await getSessionId(userId);
    try {
      await http.post(
        Uri.parse('$_baseUrl/api/session/clear'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'sessionId': sessionId}),
      ).timeout(const Duration(seconds: 5));
    } catch (_) {}

    // Remove cached session ID so a new one is generated
    _sessionIds.remove(userId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chatbot_session_$userId');
  }
}
