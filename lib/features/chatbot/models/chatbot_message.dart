/// StudyTime AI — Chatbot Message Model
class ChatbotMessage {
  final String id;
  final String role; // 'user' | 'assistant' | 'system'
  final String content;
  final DateTime timestamp;
  final String type; // 'text' | 'timetable' | 'questions' | 'progress' | 'navigation' | 'clarification' | 'error'
  final String? intent;
  final double? confidence;
  final Map<String, dynamic>? data;
  final Map<String, dynamic>? action;
  final bool isLoading;

  const ChatbotMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.type = 'text',
    this.intent,
    this.confidence,
    this.data,
    this.action,
    this.isLoading = false,
  });

  factory ChatbotMessage.user(String content) {
    return ChatbotMessage(
      id:        DateTime.now().millisecondsSinceEpoch.toString(),
      role:      'user',
      content:   content,
      timestamp: DateTime.now(),
      type:      'text',
    );
  }

  factory ChatbotMessage.loading() {
    return ChatbotMessage(
      id:        'loading_${DateTime.now().millisecondsSinceEpoch}',
      role:      'assistant',
      content:   '',
      timestamp: DateTime.now(),
      type:      'text',
      isLoading: true,
    );
  }

  factory ChatbotMessage.fromApiResponse(Map<String, dynamic> json) {
    return ChatbotMessage(
      id:         DateTime.now().millisecondsSinceEpoch.toString(),
      role:       'assistant',
      content:    json['answer'] ?? json['response'] ?? '',
      timestamp:  DateTime.now(),
      type:       json['type'] ?? 'text',
      intent:     json['intent'],
      confidence: (json['confidence'] as num?)?.toDouble(),
      data:       json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : null,
      action:     json['action'] is Map ? Map<String, dynamic>.from(json['action'] as Map) : null,
    );
  }

  factory ChatbotMessage.error(String message) {
    return ChatbotMessage(
      id:        'err_${DateTime.now().millisecondsSinceEpoch}',
      role:      'assistant',
      content:   message,
      timestamp: DateTime.now(),
      type:      'error',
    );
  }

  bool get isUser      => role == 'user';
  bool get isAssistant => role == 'assistant';
  bool get hasAction   => action != null && action!.isNotEmpty;
  bool get hasData     => data != null && data!.isNotEmpty;
  bool get isQuestion  => type == 'questions';
  bool get isTimetable => type == 'timetable';
  bool get isProgress  => type == 'progress';
  bool get isNavigation => type == 'navigation';

  String get actionType   => action?['type'] ?? '';
  String get actionScreen => action?['screen'] ?? '';
}
