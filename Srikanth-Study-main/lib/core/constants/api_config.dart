import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost/studyapp/api';
    }
    // Updated to the current local Wi-Fi IP for emulator/physical devices
    return 'http://10.43.75.33/studyapp/api';
  }
}
