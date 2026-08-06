import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studytime/core/constants/firebase_config.dart';
import 'package:studytime/features/timetable/data/timetable_service.dart';
import 'package:studytime/features/timetable/presentation/providers/timetable_provider.dart';

void main() {
  setUp(() {
    FirebaseConfig.isFirebaseAvailable = false;
    SharedPreferences.setMockInitialValues({});
  });

  test('Timetable generation and retrieval in Mock Mode', () async {
    final service = TimetableService();
    final provider = TimetableProvider();

    // Set dates
    final start = DateTime(2026, 7, 22);
    final end = DateTime(2026, 8, 22);
    provider.setStartDate(start);
    provider.setEndDate(end);
    provider.setSelectedCategory('Police SI');

    // Create timetable
    final success = await provider.createTimetable(
      userId: 'test_user_123',
      langCode: 'en',
    );

    expect(success, true);
    expect(provider.activeTimetable, isNotNull);
    expect(provider.activeTimetable!.days.isNotEmpty, true);
    expect(provider.activeTimetable!.examCategory, 'Police SI');
    expect(provider.errorMessage, isNull);

    // Retrieve via service
    final retrieved = await service.getTimetable('test_user_123');
    expect(retrieved, isNotNull);
    expect(retrieved!.days.length, provider.activeTimetable!.days.length);
  });

  test('AI Random Timetable generation and retrieval in Mock Mode', () async {
    final service = TimetableService();
    final provider = TimetableProvider();

    final start = DateTime(2026, 7, 22);
    final end = DateTime(2026, 8, 22);
    provider.setStartDate(start);
    provider.setEndDate(end);
    provider.setSelectedCategory('Police SI');

    // Create AI Random timetable
    final success = await provider.createTimetable(
      userId: 'test_user_123',
      langCode: 'en',
      isRandomAI: true,
    );

    expect(success, true);
    expect(provider.activeTimetable, isNotNull);
    expect(provider.activeTimetable!.days.isNotEmpty, true);
    expect(provider.activeTimetable!.examCategory, 'Police SI');
    
    // Check that some topic has the AI marker or fallback
    final topics = provider.activeTimetable!.days.map((d) => d.topic).toList();
    expect(topics.any((t) => t.contains('(AI Pick)') || t.contains('AI Recommended')), true);

    // Retrieve via service
    final retrieved = await service.getTimetable('test_user_123');
    expect(retrieved, isNotNull);
    expect(retrieved!.days.length, provider.activeTimetable!.days.length);
  });
}
