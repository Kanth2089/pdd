import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://10.124.138.33/studyapp/api';
    }
    // For Android emulator to access local server running on development machine
    // For iOS simulator, localhost works fine
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.124.138.33/studyapp/api';
    }
    return 'http://10.124.138.33/studyapp/api';
  }
}
