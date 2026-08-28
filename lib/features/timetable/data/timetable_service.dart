import 'dart:convert';
import 'dart:math';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/syllabus_data.dart';
import '../../../../core/constants/api_config.dart';
import '../domain/timetable_model.dart';

class TimetableService {
  final Dio _dio = Dio();

  // Generate a timetable between dates
  Future<TimetableModel> generateTimetable({
    required String userId,
    required String examCategory,
    required DateTime startDate,
    required DateTime endDate,
    required String langCode,
    bool isRandomAI = false,
  }) async {
    final List<TimetableDay> days = [];
    final subjects = SyllabusData.getSubjects(examCategory, langCode);
    
    if (subjects.isEmpty) {
      // Fallback if no subjects found
      subjects.addAll(['General Awareness', 'Reasoning', 'Aptitude']);
    }

    final int totalDays = endDate.difference(startDate).inDays + 1;

    int subjectIndex = 0;
    int topicIndexesMap = 0; // standard sequential circular index
    final random = Random();

    for (int i = 0; i < totalDays; i++) {
      final currentDayDate = startDate.add(Duration(days: i));
      final dateStr = "${currentDayDate.year}-${currentDayDate.month.toString().padLeft(2, '0')}-${currentDayDate.day.toString().padLeft(2, '0')}";
      
      // Session 1
      String subject1;
      String topic1;
      String timeSlot1;

      if (isRandomAI) {
        subject1 = subjects[random.nextInt(subjects.length)];
        final topics = SyllabusData.getTopics(examCategory, subject1, langCode);
        topic1 = topics.isNotEmpty 
            ? "${topics[random.nextInt(topics.length)]} (AI Pick)" 
            : "AI Recommended Review";
        timeSlot1 = "09:00 AM - 11:00 AM";
      } else {
        subject1 = subjects[subjectIndex % subjects.length];
        final topics = SyllabusData.getTopics(examCategory, subject1, langCode);
        topic1 = topics.isNotEmpty 
            ? topics[(topicIndexesMap) % topics.length] 
            : "General Study & Practice";
        timeSlot1 = "09:00 AM - 11:00 AM";
      }
      
      days.add(TimetableDay(
        date: dateStr,
        time: timeSlot1,
        subject: subject1,
        topic: topic1,
        chapter: 'Chapter ${1 + (i % 5)}',
        activity: 'Concept Reading',
        durationMinutes: 120,
        status: 'Pending',
        isCompleted: false,
      ));

      if (!isRandomAI) {
        topicIndexesMap++;
        if (topicIndexesMap % 2 == 0) {
          subjectIndex++;
        }
      }

      // Session 2
      String subject2;
      String topic2;
      String timeSlot2;

      if (isRandomAI) {
        subject2 = subjects[random.nextInt(subjects.length)];
        final topics = SyllabusData.getTopics(examCategory, subject2, langCode);
        topic2 = topics.isNotEmpty 
            ? "${topics[random.nextInt(topics.length)]} (AI Pick)" 
            : "AI Recommended Review";
        timeSlot2 = "02:00 PM - 04:00 PM";
      } else {
        subject2 = subjects[subjectIndex % subjects.length];
        final topics = SyllabusData.getTopics(examCategory, subject2, langCode);
        topic2 = topics.isNotEmpty 
            ? topics[(topicIndexesMap) % topics.length] 
            : "General Study & Practice";
        timeSlot2 = "02:00 PM - 04:00 PM";
      }

      days.add(TimetableDay(
        date: dateStr,
        time: timeSlot2,
        subject: subject2,
        topic: topic2,
        chapter: 'Chapter ${1 + ((i + 1) % 5)}',
        activity: 'Solve Practice Exercises',
        durationMinutes: 120,
        status: 'Pending',
        isCompleted: false,
      ));

      if (!isRandomAI) {
        topicIndexesMap++;
        if (topicIndexesMap % 2 == 0) {
          subjectIndex++;
        }
      }
    }

    final timetable = TimetableModel(
      id: "timetable_${userId}_${DateTime.now().millisecondsSinceEpoch}",
      userId: userId,
      examCategory: examCategory,
      startDate: "${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}",
      endDate: "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}",
      days: days,
    );

    await saveTimetable(timetable);
    return timetable;
  }

  // Save timetable
  Future<void> saveTimetable(TimetableModel timetable) async {
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_timetable_${timetable.userId}', jsonEncode(timetable.toMap()));
      return;
    }
    final url = '${ApiConfig.baseUrl}/timetable.php';
    debugPrint("[TimetableService] POST saving to URL: $url");
    final response = await _dio.post(
      url,
      data: timetable.toMap(),
    );
    debugPrint("[TimetableService] POST response: ${response.statusCode} - ${response.data}");

    // Log the timetable schedule event
    try {
      await _dio.post(
        '${ApiConfig.baseUrl}/user_records.php',
        data: {
          'user_id': int.parse(timetable.userId),
          'event_type': 'timetable_scheduled',
          'detail': 'Scheduled from ${timetable.startDate} to ${timetable.endDate}',
        },
      );
    } catch (e) {
      debugPrint("Error logging timetable scheduled: $e");
    }
  }

  // Get active timetable
  Future<TimetableModel?> getTimetable(String userId) async {
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('mock_timetable_$userId');
      if (data != null) {
        return TimetableModel.fromMap(jsonDecode(data));
      }
      return null;
    }
    final url = '${ApiConfig.baseUrl}/timetable.php';
    debugPrint("[TimetableService] GET fetching from URL: $url for userId: $userId");
    final response = await _dio.get(
      url,
      queryParameters: {'user_id': userId},
    );
    debugPrint("[TimetableService] GET response: ${response.statusCode} - ${response.data}");
    if (response.statusCode == 200 && response.data != null) {
      final resData = response.data;
      if (resData['status'] == 'success' && resData['data'] != null) {
        return TimetableModel.fromMap(Map<String, dynamic>.from(resData['data']));
      }
    }
    return null;
  }

  // Toggle timetable day status
  Future<void> toggleDayCompletion(TimetableModel timetable, int dayIndex) async {
    final updatedDays = List<TimetableDay>.from(timetable.days);
    final day = updatedDays[dayIndex];
    updatedDays[dayIndex] = day.copyWith(
      isCompleted: !day.isCompleted,
      status: !day.isCompleted ? 'Completed' : 'Pending',
    );
    
    final updatedTimetable = TimetableModel(
      id: timetable.id,
      userId: timetable.userId,
      examCategory: timetable.examCategory,
      startDate: timetable.startDate,
      endDate: timetable.endDate,
      days: updatedDays,
    );

    await saveTimetable(updatedTimetable);
  }

  // CRUD Day additions
  Future<void> addDay(TimetableModel timetable, TimetableDay newDay) async {
    final updatedDays = List<TimetableDay>.from(timetable.days)..add(newDay);
    final updatedTimetable = TimetableModel(
      id: timetable.id,
      userId: timetable.userId,
      examCategory: timetable.examCategory,
      startDate: timetable.startDate,
      endDate: timetable.endDate,
      days: updatedDays,
    );
    await saveTimetable(updatedTimetable);
  }

  // CRUD Day edits
  Future<void> editDay(TimetableModel timetable, int index, TimetableDay updatedDay) async {
    final updatedDays = List<TimetableDay>.from(timetable.days);
    updatedDays[index] = updatedDay;
    final updatedTimetable = TimetableModel(
      id: timetable.id,
      userId: timetable.userId,
      examCategory: timetable.examCategory,
      startDate: timetable.startDate,
      endDate: timetable.endDate,
      days: updatedDays,
    );
    await saveTimetable(updatedTimetable);
  }

  // CRUD Day deletions
  Future<void> deleteDay(TimetableModel timetable, int index) async {
    final updatedDays = List<TimetableDay>.from(timetable.days)..removeAt(index);
    final updatedTimetable = TimetableModel(
      id: timetable.id,
      userId: timetable.userId,
      examCategory: timetable.examCategory,
      startDate: timetable.startDate,
      endDate: timetable.endDate,
      days: updatedDays,
    );
    await saveTimetable(updatedTimetable);
  }
}
