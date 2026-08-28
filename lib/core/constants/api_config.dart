import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      // For Flutter Web, usually localhost or the domain hosting it.
      return 'http://localhost/studyapp/api';
    }
    
    try {
      if (Platform.isAndroid) {
        // 10.0.2.2 is the special alias to your host loopback interface (127.0.0.1 on your development machine)
        // If testing on a physical device, change this to your computer's local IP address (e.g. http://192.168.1.5/studyapp/api)
        return 'http://10.0.2.2/studyapp/api';
      }
    } catch (e) {
      // Platform.isAndroid throws on web
    }
    
    // Default fallback
    return 'http://localhost/studyapp/api';
  }

  static String get aiEngineUrl {
    if (kIsWeb) {
      return 'http://localhost:8001';
    }
    
    try {
      if (Platform.isAndroid) {
        // Android emulator loopback alias
        return 'http://10.0.2.2:8001';
      }
    } catch (e) {
      // Ignore
    }
    
    return 'http://127.0.0.1:8001';
  }
}
