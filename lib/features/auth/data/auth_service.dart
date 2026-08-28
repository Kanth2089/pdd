import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_config.dart';
import '../domain/user_model.dart';
import '../../../../core/services/activity_logger_service.dart';

// Web-only localStorage access via conditional import
// ignore: avoid_web_libraries_in_flutter
import 'auth_service_web.dart' if (dart.library.io) 'auth_service_stub.dart'
    as platform_storage;

class AuthService {
  final Dio _dio = Dio();
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static const String _sessionKey = 'current_user_json';

  /// Saves session to BOTH SharedPreferences and (on web) directly to localStorage.
  /// This ensures the session is never lost even if SharedPreferences has cold-start
  /// timing issues on Flutter Web.
  Future<void> saveSession(UserModel user) async {
    final jsonStr = jsonEncode(user.toMap());
    // 1. SharedPreferences (persistent, survives page reload on web via localStorage)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonStr);
    // 2. Direct localStorage write on web (redundant fallback)
    platform_storage.saveToLocalStorage(_sessionKey, jsonStr);
  }

  /// Reads session from SharedPreferences. Falls back to direct localStorage on web
  /// if SharedPreferences returns null (e.g. first-tick initialization race).
  Future<String?> _readSession() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonStr = prefs.getString(_sessionKey);
    if (jsonStr == null) {
      // Fallback: read directly from localStorage (web only; no-op on native)
      jsonStr = platform_storage.readFromLocalStorage(_sessionKey);
      if (jsonStr != null) {
        // Re-sync back into SharedPreferences
        await prefs.setString(_sessionKey, jsonStr);
      }
    }
    return jsonStr;
  }

  /// Clears session from both SharedPreferences and localStorage.
  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    platform_storage.removeFromLocalStorage(_sessionKey);
  }

  // Sign in
  Future<UserModel?> signIn(String email, String password) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/login.php',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          final userJson = resData['user'];
          final userModel = UserModel(
            uid: userJson['id'].toString(),
            name: userJson['username'] ?? 'User',
            email: userJson['email'] ?? email.trim(),
            password: userJson['password'] ?? password,
            selectedGoal: 'Police SI',
            studyStreak: 1,
            accuracyPercentage: 0.0,
            totalExamsAttempted: 0,
            weakSubjects: [],
            strongSubjects: [],
            weeklyPerformance: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
            testMarks: [],
          );

          await saveSession(userModel);

          // Log activity asynchronously
          ActivityLoggerService.logActivity(
            userId: userModel.uid,
            type: 'login',
            action: 'logged in',
            referenceName: 'Email Login',
          );

          return userModel;
        } else {
          throw Exception(resData['message'] ?? "Incorrect password or user not found");
        }
      } else {
        throw Exception("Server returned status code ${response.statusCode}");
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        final msg = e.response?.data?['message'] ?? e.message;
        throw Exception(msg);
      }
      rethrow;
    }
  }

  // Sign in with Google
  Future<UserModel?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        throw Exception("Google Sign-In is only available in the Android app. Please use the mobile app to sign in with Google.");
      }
      
      await _googleSignIn.initialize();
      
      final bool supportsAuth = _googleSignIn.supportsAuthenticate();
      late GoogleSignInAccount googleUser;
      
      if (supportsAuth) {
        googleUser = await _googleSignIn.authenticate(scopeHint: ['email', 'profile']);
      } else {
        throw Exception("Google Sign-In authentication is not supported on this device/platform.");
      }
      
      final emailAddress = googleUser.email;
      final displayName = googleUser.displayName;

      final response = await _dio.post(
        '${ApiConfig.baseUrl}/login.php',
        data: {
          'email': emailAddress,
          'google_login': true,
          'name': displayName ?? 'User',
        },
      );

      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          final userJson = resData['user'];
          final userModel = UserModel(
            uid: userJson['id'].toString(),
            name: userJson['username'] ?? displayName ?? 'User',
            email: userJson['email'] ?? emailAddress,
            password: userJson['password'] ?? '',
            selectedGoal: 'Police SI',
            studyStreak: 1,
            accuracyPercentage: 0.0,
            totalExamsAttempted: 0,
            weakSubjects: [],
            strongSubjects: [],
            weeklyPerformance: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
            testMarks: [],
          );

          await saveSession(userModel);
          
          // Log activity asynchronously
          ActivityLoggerService.logActivity(
            userId: userModel.uid,
            type: 'login',
            action: 'logged in',
            referenceName: 'Google Login',
          );

          return userModel;
        } else {
          throw Exception(resData['message'] ?? "Incorrect password or user not found");
        }
      } else {
        throw Exception("Server returned status code ${response.statusCode}");
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        final msg = e.response?.data?['message'] ?? e.message;
        throw Exception(msg);
      }
      rethrow;
    }
  }

  // Register
  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
    required String selectedGoal,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/register.php',
        data: {
          'username': name.trim(),
          'email': email.trim(),
          'password': password,
          'language': 'English',
        },
      );

      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          final userJson = resData['user'];
          final userModel = UserModel(
            uid: userJson['id'].toString(),
            name: userJson['username'],
            email: userJson['email'],
            selectedGoal: selectedGoal,
            studyStreak: 1,
            accuracyPercentage: 0.0,
            totalExamsAttempted: 0,
            weakSubjects: [],
            strongSubjects: [],
            weeklyPerformance: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
            testMarks: [],
          );

          // Save session locally after registration
          await saveSession(userModel);
          return userModel;
        } else {
          throw Exception(resData['message'] ?? "Registration failed");
        }
      } else {
        throw Exception("Server returned status code ${response.statusCode}");
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        final msg = e.response?.data?['message'] ?? e.message;
        throw Exception(msg);
      }
      rethrow;
    }
  }

  // Get current user details — restores session on app start/refresh
  Future<UserModel?> getCurrentUser() async {
    final jsonStr = await _readSession();
    if (jsonStr != null) {
      try {
        final map = jsonDecode(jsonStr);
        return UserModel.fromMap(Map<String, dynamic>.from(map));
      } catch (e) {
        debugPrint("Error parsing local user session: $e");
        // Corrupt session data — clear it
        await _clearSession();
      }
    }
    return null;
  }

  // Get specific user data
  Future<UserModel?> getUserData(String uid) async {
    return await getCurrentUser();
  }

  // Update user profile info
  Future<void> updateUser(UserModel user) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/update_profile.php',
        data: FormData.fromMap({
          'id': user.uid,
          'username': user.name,
        }),
      );

      if (response.statusCode == 200) {
        var resData = response.data;
        if (resData is String) {
          try {
            // Sometimes PHP outputs warnings before JSON
            final jsonStartIndex = resData.indexOf('{');
            if (jsonStartIndex != -1) {
              resData = jsonDecode(resData.substring(jsonStartIndex));
            } else {
              resData = jsonDecode(resData);
            }
          } catch (e) {
            throw Exception("Failed to parse server response");
          }
        }
        
        if (resData['status'] == 'success') {
          await saveSession(user);
        } else {
          throw Exception(resData['message'] ?? "Failed to update profile");
        }
      } else {
        throw Exception("Server returned status code ${response.statusCode}");
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        final msg = e.response?.data?['message'] ?? e.message;
        throw Exception(msg);
      }
      rethrow;
    }
  }

  // Reset Password
  Future<void> resetPassword(String email) async {
    // Mock or API call if supported
  }

  // Send Email Verification
  Future<void> sendEmailVerification() async {
    // Mocked for shared local DB mode
  }

  // Check Email Verification Status
  Future<bool> isEmailVerified() async {
    return true; // Auto verify since using local DB auth
  }

  // Sign out — ONLY called on explicit user logout
  Future<void> signOut() async {
    final userJson = await _readSession();
    if (userJson != null) {
      try {
        final map = jsonDecode(userJson);
        ActivityLoggerService.logActivity(
          userId: map['uid']?.toString() ?? '0',
          type: 'logout',
          action: 'logged out',
        );
      } catch (_) {}
    }
    await _clearSession();
  }
}
