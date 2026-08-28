import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_config.dart';

class AdminProvider with ChangeNotifier {
  Map<String, int> _counts = {
    'users': 0,
    'questions': 0,
    'books': 0,
    'exams': 0,
    'categories': 0,
    'attempts': 0,
    'support_issues': 0,
    'timetables': 0,
    'subjects': 0,
  };

  bool _isLoadingStats = false;
  String _errorMessage = '';

  Map<String, int> get counts => _counts;
  bool get isLoadingStats => _isLoadingStats;
  String get errorMessage => _errorMessage;

  Future<void> fetchDashboardStats() async {
    _isLoadingStats = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/admin_stats.php');
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['counts'] != null) {
          _counts = Map<String, int>.from(data['counts']);
        } else {
          _errorMessage = data['message'] ?? 'Failed to load statistics.';
        }
      } else {
        _errorMessage = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Unable to load dashboard statistics.\nPlease check the server connection.';
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }
}
