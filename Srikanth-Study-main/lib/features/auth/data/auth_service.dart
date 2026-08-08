import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_config.dart';
import '../domain/user_model.dart';

class AuthService {
  final Dio _dio = Dio();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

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
            selectedGoal: 'Police SI',
            studyStreak: 1,
            accuracyPercentage: 0.0,
            totalExamsAttempted: 0,
            weakSubjects: [],
            strongSubjects: [],
            weeklyPerformance: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
            testMarks: [],
          );

          // Save session locally
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_user_json', jsonEncode(userModel.toMap()));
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
  Future<UserModel?> signInWithGoogle([String? customEmail]) async {
    try {
      String emailAddress;
      String? displayName;
      
      if (customEmail != null && customEmail.isNotEmpty) {
        emailAddress = customEmail.trim();
      } else {
        // Trigger official Google Sign-In flow
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          // User cancelled the flow
          return null;
        }
        emailAddress = googleUser.email;
        displayName = googleUser.displayName;
      }

      final response = await _dio.post(
        '${ApiConfig.baseUrl}/login.php',
        data: {
          'email': emailAddress,
          'google_login': true,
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
            selectedGoal: 'Police SI',
            studyStreak: 1,
            accuracyPercentage: 0.0,
            totalExamsAttempted: 0,
            weakSubjects: [],
            strongSubjects: [],
            weeklyPerformance: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
            testMarks: [],
          );

          // Save session locally
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_user_json', jsonEncode(userModel.toMap()));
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

          // Save session locally
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_user_json', jsonEncode(userModel.toMap()));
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

  // Get current user details
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('current_user_json');
    if (jsonStr != null) {
      try {
        final map = jsonDecode(jsonStr);
        return UserModel.fromMap(Map<String, dynamic>.from(map));
      } catch (e) {
        print("Error parsing local user session: $e");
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_json', jsonEncode(user.toMap()));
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

  // Sign out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_json');
  }
}
