import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static String? _customIP;

  static String get customIP => _customIP ?? '10.124.138.33';

  static set customIP(String val) {
    _customIP = val;
  }

  // Load custom IP from SharedPreferences
  static Future<void> loadCustomIP() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _customIP = prefs.getString('custom_api_ip');
    } catch (_) {}
  }

  // Save custom IP to SharedPreferences
  static Future<void> saveCustomIP(String val) async {
    try {
      _customIP = val;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('custom_api_ip', val);
    } catch (_) {}
  }

  static String get baseUrl {
    if (kIsWeb) {
      final host = Uri.base.host.isNotEmpty ? Uri.base.host : 'localhost';
      return 'http://$host/studyapp/api';
    }
    // Desktop apps (Windows/macOS/Linux) can connect to localhost directly
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return 'http://localhost/studyapp/api';
    }
    // Mobile uses the custom (or default) IP address
    return 'http://$customIP/studyapp/api';
  }
}
