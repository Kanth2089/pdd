import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';

class ActivityLoggerService {
  /// Logs an activity to the backend.
  /// 
  /// [userId] The ID of the user performing the action.
  /// [type] One of: 'login', 'logout', 'book', 'timetable', 'exam', 'profile', 'question'
  /// [action] Action performed, e.g., 'opened', 'created', 'updated', 'completed'
  /// [referenceId] Optional numeric ID for the referenced entity
  /// [referenceName] Optional string name for the referenced entity
  /// [metadata] Optional map of extra data to store
  static Future<void> logActivity({
    required String userId,
    required String type,
    required String action,
    int? referenceId,
    String? referenceName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/log_activity.php');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': int.tryParse(userId) ?? 0,
          'activity_type': type,
          'activity_action': action,
          'reference_id': referenceId,
          'reference_name': referenceName,
          'metadata': metadata,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] != 'success') {
          debugPrint("Failed to log activity: ${data['message']}");
        }
      } else {
        debugPrint("Failed to log activity: HTTP ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error logging activity: $e");
    }
  }
}
