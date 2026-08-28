import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_config.dart';
import '../../auth/domain/user_model.dart';
import '../domain/question_model.dart';
import '../domain/result_model.dart';

class ExamsService {
  final Dio _dio = Dio();

  static final List<QuestionModel> _defaultQuestions = [
    QuestionModel(
      id: 'q_sch1',
      category: 'School',
      subject: 'Science',
      topic: 'Chemical Reactions',
      difficulty: 'Easy',
      questionEn: 'What is the chemical formula of rust?',
      questionTe: 'తుప్పు యొక్క రసాయన సూత్రం ఏమిటి?',
      optionsEn: ['Fe2O3', 'Fe3O4', 'FeO', 'Fe(OH)2'],
      optionsTe: ['Fe2O3', 'Fe3O4', 'FeO', 'Fe(OH)2'],
      correctOptionIndex: 0,
      explanationEn: 'Rust is hydrated iron(III) oxide, chemically formulated as Fe2O3.',
      explanationTe: 'తుప్పు అనేది హైడ్రేటెడ్ ఐరన్(III) ఆక్సైడ్, దీని రసాయన సూత్రం Fe2O3.',
    ),
    QuestionModel(
      id: 'q1',
      category: 'Police SI',
      subject: 'Polity',
      topic: 'Criminal Procedure',
      difficulty: 'Hard',
      questionEn: 'Which section of Indian Penal Code deals with punishment of abetment?',
      questionTe: 'భారతీయ శిక్షాస్మృతి ఏ సెక్షన్ ప్రేరేపణ శిక్ష గురించి తెలియజేస్తుంది?',
      optionsEn: ['Section 109', 'Section 120', 'Section 302', 'Section 376'],
      optionsTe: ['సెక్షన్ 109', 'సెక్షన్ 120', 'సెక్షన్ 302', 'సెక్షన్ 376'],
      correctOptionIndex: 0,
      explanationEn: 'Section 109 of IPC deals with the punishment of abetment if the act abetted is committed in consequence.',
      explanationTe: 'ప్రేరేపించబడిన చర్య దాని పర్యవసానంగా జరిగితే, ప్రేరేపణ శిక్ష గురించి ఐపిసి సెక్షన్ 109 వివరిస్తుంది.',
    ),
  ];

  // Fetch all questions
  Future<List<QuestionModel>> getQuestions() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/exams.php');
      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          final List<dynamic> list = resData['questions'];
          if (list.isEmpty) {
            return _defaultQuestions;
          }
          return _parseQuestions(list);
        }
      }
    } catch (e) {
      debugPrint("Error fetching questions from database: $e");
    }
    return _defaultQuestions;
  }

  // Alias for admin screen
  Future<List<QuestionModel>> getAllQuestions() async {
    return await getQuestions();
  }

  // Fetch exams filtered by category
  Future<List<Map<String, dynamic>>> getExamsByCategory(String category) async {
    try {
      final response = await _dio.get(
        '${ApiConfig.baseUrl}/get_exams_by_category.php',
        queryParameters: {
          'category': category,
        },
      );
      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          return List<Map<String, dynamic>>.from(resData['exams'] ?? []);
        }
      }
    } catch (e) {
      debugPrint("Error fetching exams by category: $e");
    }
    return [];
  }

  // Fetch questions filtered by exam
  Future<List<QuestionModel>> getQuestionsByExam(int examId, {int page = 1, int limit = 100, bool random = false}) async {
    try {
      final response = await _dio.get(
        '${ApiConfig.baseUrl}/get_exam_questions.php',
        queryParameters: {
          'exam_id': examId,
          'page': page,
          'limit': limit,
          'random': random,
        },
      );
      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          final List<dynamic> list = resData['questions'];
          if (list.isEmpty) {
            return [];
          }
          return _parseQuestions(list);
        }
      }
    } catch (e) {
      debugPrint("Error fetching questions by exam: $e");
    }
    return [];
  }

  List<QuestionModel> _parseQuestions(List<dynamic> list) {
    return list.map((json) {
      final options = [
        (json['option1'] ?? json['option_a'] ?? '').toString(),
        (json['option2'] ?? json['option_b'] ?? '').toString(),
        (json['option3'] ?? json['option_c'] ?? '').toString(),
        (json['option4'] ?? json['option_d'] ?? '').toString()
      ];
      final answer = (json['answer'] ?? json['correct_answer'] ?? '').toString();
      int correctIndex = options.indexWhere((opt) => opt.toLowerCase() == answer.toLowerCase());
      if (correctIndex == -1) correctIndex = 0;

      return QuestionModel(
        id: json['id'].toString(),
        category: json['category'] ?? 'General',
        subject: json['subject'] ?? 'General',
        topic: json['topic'] ?? 'Exam Section',
        difficulty: json['difficulty'] ?? 'Medium',
        questionEn: json['question'] ?? '',
        questionTe: json['question'] ?? '',
        optionsEn: options,
        optionsTe: options,
        correctOptionIndex: correctIndex,
        explanationEn: json['explanation'] ?? 'Correct answer is: $answer',
        explanationTe: json['explanation'] ?? 'సరైన సమాధానం: $answer',
      );
    }).toList();
  }

  // Save Exam Result
  Future<void> saveResult(ResultModel result) async {
    final prefs = await SharedPreferences.getInstance();
    final String? resultsJson = prefs.getString('mock_results');
    final List<dynamic> list = resultsJson != null ? jsonDecode(resultsJson) : [];
    list.add(result.toMap());
    await prefs.setString('mock_results', jsonEncode(list));
    await updateUserPerformanceStats(result.userId);
    
    // Also send to backend for admin tracking
    try {
      await _dio.post(
        '${ApiConfig.baseUrl}/save_attempt.php',
        data: {
          'user_id': result.userId,
          'category': result.category,
          'subject': 'General',
          'topic': 'General',
          'score': result.score,
          'total_questions': result.totalQuestions,
          'correct_answers': result.correctAnswers,
          'wrong_answers': result.wrongAnswers,
          'started_at': DateTime.now().subtract(Duration(seconds: result.durationSeconds)).toIso8601String(),
          'completed_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      debugPrint("Failed to sync exam result to server: $e");
    }
  }

  // Fetch results for User
  Future<List<ResultModel>> getUserResults(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? resultsJson = prefs.getString('mock_results');
    if (resultsJson != null) {
      final List<dynamic> list = jsonDecode(resultsJson);
      final allResults = list.map((item) => ResultModel.fromMap(Map<String, dynamic>.from(item))).toList();
      return allResults.where((r) => r.userId == userId).toList();
    }
    return [];
  }

  // Compute and update user performance statistics
  Future<void> updateUserPerformanceStats(String userId) async {
    final results = await getUserResults(userId);
    if (results.isEmpty) return;

    int totalAttempted = results.length;
    double totalAccuracySum = 0.0;
    List<int> testMarks = [];
    
    Map<String, int> correctByCat = {};
    Map<String, int> totalByCat = {};
    
    results.sort((a, b) => a.date.compareTo(b.date));
    List<double> weeklyPerformance = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];

    for (int i = 0; i < results.length; i++) {
      final res = results[i];
      totalAccuracySum += res.accuracy;
      testMarks.add(res.score);
      
      final cat = res.category;
      correctByCat[cat] = (correctByCat[cat] ?? 0) + res.correctAnswers;
      totalByCat[cat] = (totalByCat[cat] ?? 0) + res.totalQuestions;

      int targetIdx = i - (results.length - 7);
      if (targetIdx >= 0 && targetIdx < 7) {
        weeklyPerformance[targetIdx] = res.score.toDouble();
      }
    }

    double averageAccuracy = totalAccuracySum / totalAttempted;
    List<String> strongSubjects = [];
    List<String> weakSubjects = [];

    totalByCat.forEach((cat, total) {
      final correct = correctByCat[cat] ?? 0;
      final acc = (correct / total) * 100;
      if (acc >= 70.0) {
        strongSubjects.add(cat);
      } else {
        weakSubjects.add(cat);
      }
    });

    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('current_user_json');
    if (jsonStr != null) {
      final map = jsonDecode(jsonStr);
      final user = UserModel.fromMap(Map<String, dynamic>.from(map));
      final updatedUser = user.copyWith(
        totalExamsAttempted: totalAttempted,
        accuracyPercentage: averageAccuracy,
        testMarks: testMarks,
        strongSubjects: strongSubjects,
        weakSubjects: weakSubjects,
        weeklyPerformance: weeklyPerformance,
        studyStreak: user.studyStreak + 1,
      );
      await prefs.setString('current_user_json', jsonEncode(updatedUser.toMap()));
    }
  }

  // Admin features: Add Question
  Future<void> addQuestion(QuestionModel question) async {
    try {
      await _dio.post(
        '${ApiConfig.baseUrl}/exams.php',
        data: {
          'category': question.category,
          'question': question.questionEn,
          'option1': question.optionsEn.isNotEmpty ? question.optionsEn[0] : '',
          'option2': question.optionsEn.length > 1 ? question.optionsEn[1] : '',
          'option3': question.optionsEn.length > 2 ? question.optionsEn[2] : '',
          'option4': question.optionsEn.length > 3 ? question.optionsEn[3] : '',
          'answer': question.optionsEn.length > question.correctOptionIndex 
              ? question.optionsEn[question.correctOptionIndex] 
              : '',
        },
      );
    } catch (e) {
      debugPrint("Error adding question to database: $e");
      rethrow;
    }
  }

  // Admin features: Edit Question
  Future<void> editQuestion(QuestionModel question) async {
    await addQuestion(question);
  }

  // Admin features: Delete Question
  Future<void> deleteQuestion(String questionId) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/admin_delete_question.php',
        data: {
          'admin_key': 'admin_uid_20',
          'id': questionId
        },
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] != true && data['status'] != 'success') {
          throw Exception(data['message'] ?? 'Failed to delete question');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("Error deleting question: $e");
      rethrow;
    }
  }
}
