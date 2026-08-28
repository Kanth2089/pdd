import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';

class AiApiService {
  static const String endpoint = '/ai_chat.php';

  static Future<Map<String, dynamic>> sendChatMessage({
    required String message,
    required String intent,
    String? category,
    String? subject,
    String? topic,
    String? difficulty,
    String? language,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      
      final payload = {
        'message': message,
        'action': 'chat',
      };
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'reply': 'Server error: ${response.statusCode}',
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'reply': 'Request timed out. The AI might be taking too long.',
      };
    } catch (e) {
      return {
        'success': false,
        'reply': 'Network error. Please check your connection.',
      };
    }
  }

  static Future<Map<String, dynamic>> generateQuestions({
    required int quantity,
    required String category,
    required String subject,
    required String topic,
    required String difficulty,
    required String language,
    int offset = 0,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      
      // We pass the parameters as if it were a natural language request
      // and the NLP will parse it if offset is 0, or we just pass total_requested.
      final payload = {
        'message': 'Generate $quantity $difficulty questions on $topic ($subject) in $language for $category exam.',
        'action': 'chat',
        'total_requested': quantity,
        'offset': offset,
        'batch_size': 25,
      };
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'reply': 'Server error: ${response.statusCode}',
          'questions': [],
        };
      }
    } on TimeoutException {
      return {
        'success': false,
        'reply': 'Request timed out while generating questions.',
        'questions': [],
      };
    } catch (e) {
      return {
        'success': false,
        'reply': 'Network error. Please check your connection.',
        'questions': [],
      };
    }
  }

  static Future<Map<String, dynamic>> clearChat() async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      
      final payload = {
        'action': 'clear',
      };
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'success': false, 'reply': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'reply': 'Network error.'};
    }
  }
}
