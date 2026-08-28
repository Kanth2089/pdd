class TimetableDay {
  final String date; // YYYY-MM-DD
  final String time; // e.g. "09:00 AM - 11:00 AM"
  final String subject;
  final String topic;
  final String chapter;
  final String activity;
  final int durationMinutes;
  final String status; // "Pending", "In Progress", "Completed"
  final bool isCompleted;

  TimetableDay({
    required this.date,
    required this.time,
    required this.subject,
    required this.topic,
    this.chapter = 'Chapter 1',
    this.activity = 'Concept Reading',
    this.durationMinutes = 60,
    this.status = 'Pending',
    this.isCompleted = false,
  });

  TimetableDay copyWith({
    String? date,
    String? time,
    String? subject,
    String? topic,
    String? chapter,
    String? activity,
    int? durationMinutes,
    String? status,
    bool? isCompleted,
  }) {
    return TimetableDay(
      date: date ?? this.date,
      time: time ?? this.time,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      chapter: chapter ?? this.chapter,
      activity: activity ?? this.activity,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'time': time,
      'subject': subject,
      'topic': topic,
      'chapter': chapter,
      'activity': activity,
      'durationMinutes': durationMinutes,
      'status': status,
      'isCompleted': isCompleted,
    };
  }

  factory TimetableDay.fromMap(Map<String, dynamic> map) {
    return TimetableDay(
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      subject: map['subject'] ?? '',
      topic: map['topic'] ?? '',
      chapter: map['chapter'] ?? 'Chapter 1',
      activity: map['activity'] ?? 'Concept Reading',
      durationMinutes: map['durationMinutes'] ?? 60,
      status: map['status'] ?? 'Pending',
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class TimetableModel {
  final String id;
  final String userId;
  final String examCategory;
  final String startDate; // YYYY-MM-DD
  final String endDate; // YYYY-MM-DD
  final List<TimetableDay> days;

  TimetableModel({
    required this.id,
    required this.userId,
    required this.examCategory,
    required this.startDate,
    required this.endDate,
    required this.days,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'examCategory': examCategory,
      'startDate': startDate,
      'endDate': endDate,
      'days': days.map((x) => x.toMap()).toList(),
    };
  }

  factory TimetableModel.fromMap(Map<String, dynamic> map) {
    return TimetableModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      examCategory: map['examCategory'] ?? '',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
      days: List<TimetableDay>.from(
        (map['days'] as List?)?.map((x) => TimetableDay.fromMap(Map<String, dynamic>.from(x as Map))) ?? [],
      ),
    );
  }
}
