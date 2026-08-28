import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/timetable_service.dart';
import '../../domain/timetable_model.dart';
import '../../../../core/services/activity_logger_service.dart';

class TimetableProvider extends ChangeNotifier {
  final TimetableService _timetableService = TimetableService();

  TimetableModel? _activeTimetable;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isOfflineMode = false;

  DateTime? _startDate = DateTime.now();
  DateTime? _endDate = DateTime.now().add(const Duration(days: 30));
  String _selectedExamCategory = 'Police SI';

  TimetableModel? get activeTimetable => _activeTimetable;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isOfflineMode => _isOfflineMode;

  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get selectedExamCategory => _selectedExamCategory;

  void setStartDate(DateTime date) {
    _startDate = date;
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    _endDate = date;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedExamCategory = category;
    notifyListeners();
  }

  // Helper to save offline local timetable
  Future<void> _saveOffline(TimetableModel timetable) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mock_timetable_${timetable.userId}', jsonEncode(timetable.toMap()));
  }

  // Load user active timetable
  Future<void> loadActiveTimetable(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    _isOfflineMode = false;
    notifyListeners();
    try {
      _activeTimetable = await _timetableService.getTimetable(userId);
      if (_activeTimetable != null) {
        _startDate = DateTime.tryParse(_activeTimetable!.startDate) ?? _startDate;
        _endDate = DateTime.tryParse(_activeTimetable!.endDate) ?? _endDate;
        _selectedExamCategory = _activeTimetable!.examCategory;
      }
    } catch (e) {
      _isOfflineMode = true;
      debugPrint("[TimetableProvider] Server unreachable: $e. Falling back to local offline timetable.");
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('mock_timetable_$userId');
      if (data != null) {
        _activeTimetable = TimetableModel.fromMap(jsonDecode(data));
        if (_activeTimetable != null) {
          _startDate = DateTime.tryParse(_activeTimetable!.startDate) ?? _startDate;
          _endDate = DateTime.tryParse(_activeTimetable!.endDate) ?? _endDate;
          _selectedExamCategory = _activeTimetable!.examCategory;
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generate a new timetable
  Future<bool> createTimetable({
    required String userId,
    required String langCode,
    bool isRandomAI = false,
  }) async {
    if (_startDate == null || _endDate == null) {
      _errorMessage = "Please select both start and end dates";
      notifyListeners();
      return false;
    }

    if (_endDate!.isBefore(_startDate!)) {
      _errorMessage = "End date must be after start date";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _activeTimetable = await _timetableService.generateTimetable(
        userId: userId,
        examCategory: _selectedExamCategory,
        startDate: _startDate!,
        endDate: _endDate!,
        langCode: langCode,
        isRandomAI: isRandomAI,
      );
      _isOfflineMode = false;
      
      ActivityLoggerService.logActivity(
        userId: userId,
        type: 'timetable',
        action: 'created',
        referenceName: 'Timetable generated for $_selectedExamCategory',
      );

      return true;
    } catch (e) {
      _isOfflineMode = true;
      debugPrint("[TimetableProvider] Server unreachable during generate. Generating locally.");
      _activeTimetable = await _timetableService.generateTimetable(
        userId: userId,
        examCategory: _selectedExamCategory,
        startDate: _startDate!,
        endDate: _endDate!,
        langCode: langCode,
        isRandomAI: isRandomAI,
      );
      await _saveOffline(_activeTimetable!);
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle day's completion
  Future<void> toggleDay(int dayIndex) async {
    if (_activeTimetable == null) return;
    try {
      await _timetableService.toggleDayCompletion(_activeTimetable!, dayIndex);
      _activeTimetable = await _timetableService.getTimetable(_activeTimetable!.userId);
      _isOfflineMode = false;
      notifyListeners();
    } catch (e) {
      _isOfflineMode = true;
      final updatedDays = List<TimetableDay>.from(_activeTimetable!.days);
      final day = updatedDays[dayIndex];
      updatedDays[dayIndex] = day.copyWith(
        isCompleted: !day.isCompleted,
        status: !day.isCompleted ? 'Completed' : 'Pending',
      );
      _activeTimetable = TimetableModel(
        id: _activeTimetable!.id,
        userId: _activeTimetable!.userId,
        examCategory: _activeTimetable!.examCategory,
        startDate: _activeTimetable!.startDate,
        endDate: _activeTimetable!.endDate,
        days: updatedDays,
      );
      await _saveOffline(_activeTimetable!);
      notifyListeners();
    }
  }

  // Add timetable entry
  Future<void> addTimetableEntry(TimetableDay entry, {required String userId}) async {
    try {
      _isLoading = true;
      notifyListeners();
      if (_activeTimetable == null) {
        final newTimetable = TimetableModel(
          id: "timetable_${userId}_${DateTime.now().millisecondsSinceEpoch}",
          userId: userId,
          examCategory: 'Custom',
          startDate: entry.date,
          endDate: entry.date,
          days: [entry],
        );
        await _timetableService.saveTimetable(newTimetable);
        _activeTimetable = newTimetable;
        _isOfflineMode = false;
        
        ActivityLoggerService.logActivity(
          userId: userId,
          type: 'timetable',
          action: 'added entry',
          referenceName: entry.subject,
        );
      } else {
        await _timetableService.addDay(_activeTimetable!, entry);
        _activeTimetable = await _timetableService.getTimetable(_activeTimetable!.userId);
        _isOfflineMode = false;
        
        ActivityLoggerService.logActivity(
          userId: userId,
          type: 'timetable',
          action: 'added entry',
          referenceName: entry.subject,
        );
      }
    } catch (e) {
      _isOfflineMode = true;
      debugPrint("[TimetableProvider] Server unreachable during add entry. Saving locally.");
      if (_activeTimetable == null) {
        _activeTimetable = TimetableModel(
          id: "timetable_${userId}_${DateTime.now().millisecondsSinceEpoch}",
          userId: userId,
          examCategory: 'Custom',
          startDate: entry.date,
          endDate: entry.date,
          days: [entry],
        );
      } else {
        final updatedDays = List<TimetableDay>.from(_activeTimetable!.days)..add(entry);
        _activeTimetable = TimetableModel(
          id: _activeTimetable!.id,
          userId: _activeTimetable!.userId,
          examCategory: _activeTimetable!.examCategory,
          startDate: _activeTimetable!.startDate,
          endDate: _activeTimetable!.endDate,
          days: updatedDays,
        );
      }
      await _saveOffline(_activeTimetable!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Edit timetable entry
  Future<void> editTimetableEntry(int index, TimetableDay entry) async {
    if (_activeTimetable == null) return;
    try {
      _isLoading = true;
      notifyListeners();
      await _timetableService.editDay(_activeTimetable!, index, entry);
      _activeTimetable = await _timetableService.getTimetable(_activeTimetable!.userId);
      _isOfflineMode = false;
      
      ActivityLoggerService.logActivity(
        userId: _activeTimetable!.userId,
        type: 'timetable',
        action: 'edited entry',
        referenceName: entry.subject,
      );
    } catch (e) {
      _isOfflineMode = true;
      debugPrint("[TimetableProvider] Server unreachable during edit. Editing locally.");
      final updatedDays = List<TimetableDay>.from(_activeTimetable!.days);
      updatedDays[index] = entry;
      _activeTimetable = TimetableModel(
        id: _activeTimetable!.id,
        userId: _activeTimetable!.userId,
        examCategory: _activeTimetable!.examCategory,
        startDate: _activeTimetable!.startDate,
        endDate: _activeTimetable!.endDate,
        days: updatedDays,
      );
      await _saveOffline(_activeTimetable!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete timetable entry
  Future<void> deleteTimetableEntry(int index) async {
    if (_activeTimetable == null) return;
    try {
      _isLoading = true;
      notifyListeners();
      await _timetableService.deleteDay(_activeTimetable!, index);
      _activeTimetable = await _timetableService.getTimetable(_activeTimetable!.userId);
      _isOfflineMode = false;
    } catch (e) {
      _isOfflineMode = true;
      debugPrint("[TimetableProvider] Server unreachable during delete. Deleting locally.");
      final updatedDays = List<TimetableDay>.from(_activeTimetable!.days)..removeAt(index);
      _activeTimetable = TimetableModel(
        id: _activeTimetable!.id,
        userId: _activeTimetable!.userId,
        examCategory: _activeTimetable!.examCategory,
        startDate: _activeTimetable!.startDate,
        endDate: _activeTimetable!.endDate,
        days: updatedDays,
      );
      await _saveOffline(_activeTimetable!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
