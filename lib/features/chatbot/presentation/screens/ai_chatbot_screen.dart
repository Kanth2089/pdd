import 'dart:async';
import 'dart:ui';
import '../../../../core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import '../../models/chatbot_message.dart';
import '../../services/chatbot_service.dart';

/// StudyTime AI — Chatbot Screen
/// Full-screen offline AI Study Coach chat interface.
class AiChatbotScreen extends StatefulWidget {
  final int userId;
  final String username;

  const AiChatbotScreen({
    super.key,
    required this.userId,
    required this.username,
  });

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen>
    with TickerProviderStateMixin {
  final ChatbotService _service = ChatbotService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  final List<ChatbotMessage> _messages = [];
  bool _isLoading = false;
  bool _engineOnline = false;
  bool _checkingEngine = true;

  // Quick actions shown as chips
  static const List<Map<String, String>> _quickActions = [
    {'label': '📅 Create Timetable',      'msg': 'Create a study timetable for today'},
    {'label': '📝 Practice Questions',     'msg': 'Give me 20 practice questions'},
    {'label': '📊 Show My Progress',       'msg': 'Show my study progress'},
    {'label': '🎯 Exam Preparation',       'msg': 'Help me prepare for my exam'},
    {'label': '💡 Study Tips',             'msg': 'Give me study tips and techniques'},
    {'label': '⏱️ Start Timer',            'msg': 'Start a study timer'},
  ];

  @override
  void initState() {
    super.initState();
    _checkEngineStatus();
    _addWelcomeMessage();
  }

  Future<void> _checkEngineStatus() async {
    final online = await _service.isEngineOnline();
    if (mounted) {
      setState(() {
        _engineOnline   = online;
        _checkingEngine = false;
      });
    }
  }

  void _addWelcomeMessage() {
    _messages.add(ChatbotMessage(
      id:        'welcome',
      role:      'assistant',
      content:   'Hi ${widget.username}! 👋 I\'m your **StudyTime AI Study Coach**.\n\n'
                 'I can help you with:\n'
                 '• 📅 Study timetables\n'
                 '• 📝 Practice questions & MCQs\n'
                 '• 📊 Progress analytics\n'
                 '• 🎯 Exam preparation\n'
                 '• 💡 Study strategies\n\n'
                 'What would you like to do today?',
      timestamp: DateTime.now(),
      type:      'text',
    ));
  }

  Future<void> _sendMessage([String? quickMessage]) async {
    final text = (quickMessage ?? _inputController.text).trim();
    if (text.isEmpty || _isLoading) return;

    _inputController.clear();
    _focusNode.unfocus();

    final userMsg = ChatbotMessage.user(text);
    setState(() {
      _messages.add(userMsg);
      _isLoading = true;
    });
    _scrollToBottom();

    final response = await _service.sendMessage(
      userId:  widget.userId,
      message: text,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _messages.add(response);
      });
      _scrollToBottom();

      // Handle navigation actions
      if (response.hasAction) {
        _handleAction(response.action!);
      }
    }
  }

  void _handleAction(Map<String, dynamic> action) {
    final screen = action['screen'] as String? ?? '';
    final type   = action['type']   as String? ?? '';

    if (type == 'navigate' || type == 'view_timetable') {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        switch (screen) {
          case 'timetable':
            _navigateTo('/timetable');
            break;
          case 'exams':
            _navigateTo('/exams');
            break;
          case 'books':
            _navigateTo('/books');
            break;
          case 'progress':
            _navigateTo('/progress');
            break;
          case 'profile':
            _navigateTo('/profile');
            break;
          case 'settings':
            _navigateTo('/settings');
            break;
        }
      });
    }
  }

  void _navigateTo(String route) {
    try {
      Navigator.of(context).pushNamed(route);
    } catch (_) {}
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _addWelcomeMessage();
    });
    _service.clearSession(widget.userId);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            _buildMessageList(),
            if (!_isLoading) _buildQuickActions(),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF3B82F6)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'StudyTime AI',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                _engineOnline ? 'Online • Ready' : (_checkingEngine ? 'Connecting...' : 'Offline'),
                style: TextStyle(
                  color: _engineOnline ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
          tooltip: 'Clear chat',
          onPressed: _clearChat,
        ),
      ],
    );
  }

  Widget _buildStatusBar() {
    if (_engineOnline) return const SizedBox.shrink();
    if (_checkingEngine) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        color: const Color(0xFF1E293B),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF59E0B))),
            SizedBox(width: 8),
            Text('Connecting to AI engine...', style: TextStyle(color: Color(0xFFF59E0B), fontSize: 12)),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      color: const Color(0xFF7C2D12),
      child: const Text(
        '⚠️ AI engine offline — start start_ai_engine.bat',
        style: TextStyle(color: Color(0xFFFEA04C), fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildMessageList() {
    return Expanded(
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _messages.length + (_isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (_isLoading && index == _messages.length) {
            return _buildTypingIndicator();
          }
          return _buildMessageBubble(_messages[index]);
        },
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _AnimatedDot(delay: Duration(milliseconds: i * 150))),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatbotMessage msg) {
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isUser
                    ? AppColors.primaryGradient
                    : null,
                color: isUser ? null : AppColors.cardBg,
                borderRadius: BorderRadius.only(
                  topLeft:     const Radius.circular(18),
                  topRight:    const Radius.circular(18),
                  bottomLeft:  Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _buildMessageContent(msg),
            ),
            // Action buttons for responses with data
            if (!isUser && msg.hasAction && msg.actionScreen.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: _buildActionButton(msg),
              ),
            // Timestamp
            Padding(
              padding: EdgeInsets.only(
                top: 2, left: isUser ? 0 : 8, right: isUser ? 8 : 0,
              ),
              child: Text(
                _formatTime(msg.timestamp),
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(ChatbotMessage msg) {
    if (msg.isLoading) return const SizedBox.shrink();

    // Render rich text by splitting on ** for bold
    final style = TextStyle(
      color: msg.isUser ? Colors.white : const Color(0xFFE2E8F0),
      fontSize: 14,
      height: 1.5,
    );

    if (msg.isTimetable && msg.hasData) {
      return _buildTimetablePreview(msg, style);
    }

    if (msg.isQuestion && msg.hasData) {
      return _buildQuestionsPreview(msg, style);
    }

    return _buildRichText(msg.content, style);
  }

  Widget _buildRichText(String text, TextStyle baseStyle) {
    // Simple bold renderer for **text**
    final parts = text.split('**');
    final spans = <TextSpan>[];
    for (int i = 0; i < parts.length; i++) {
      if (i.isOdd) {
        spans.add(TextSpan(
          text: parts[i],
          style: baseStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
        ));
      } else {
        spans.add(TextSpan(text: parts[i], style: baseStyle));
      }
    }
    return RichText(text: TextSpan(children: spans));
  }

  Widget _buildTimetablePreview(ChatbotMessage msg, TextStyle style) {
    final data = msg.data!;
    final entries = (data['entries'] as List?)?.take(4).toList() ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRichText(msg.content, style),
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['date']?.toString() ?? '',
                  style: const TextStyle(
                    color: Color(0xFF6C63FF), fontSize: 12, fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                ...entries.map((e) {
                  final isStudy = e['type'] == 'study';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Text(
                          e['time'] ?? '',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isStudy ? Icons.book_rounded : Icons.coffee_rounded,
                          size: 12,
                          color: isStudy ? const Color(0xFF22C55E) : const Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${e['subject']} — ${e['duration']}',
                            style: TextStyle(
                              color: isStudy ? const Color(0xFFE2E8F0) : const Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if ((data['total_sessions'] as int? ?? 0) > 4)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '+ ${(data['total_sessions'] as int) - 4} more sessions',
                      style: const TextStyle(color: Color(0xFF6C63FF), fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuestionsPreview(ChatbotMessage msg, TextStyle style) {
    final questions = (msg.data?['questions'] as List?)?.take(2).toList() ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRichText(msg.content, style),
        if (questions.isNotEmpty) ...[
          const SizedBox(height: 10),
          ...questions.asMap().entries.map((entry) {
            final i   = entry.key;
            final q   = entry.value as Map;
            final opts = q['options'] as List? ?? [];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Q${i + 1}: ${q['question']}',
                    style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  ...opts.asMap().entries.map((o) {
                    final labels = ['A', 'B', 'C', 'D'];
                    final label  = labels[o.key];
                    final isAns  = label == q['answer'];
                    return Text(
                      '  $label. ${o.value}',
                      style: TextStyle(
                        color: isAns ? const Color(0xFF22C55E) : const Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: isAns ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildActionButton(ChatbotMessage msg) {
    String label;
    IconData icon;
    switch (msg.actionScreen) {
      case 'timetable': label = 'Open Timetable'; icon = Icons.calendar_today_rounded; break;
      case 'exams':     label = 'Open Practice';  icon = Icons.quiz_rounded;           break;
      case 'progress':  label = 'View Progress';  icon = Icons.bar_chart_rounded;      break;
      case 'books':     label = 'Open Books';     icon = Icons.menu_book_rounded;      break;
      default:          return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () => _handleAction(msg.action!),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF6C63FF)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF6C63FF)),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Color(0xFF6C63FF), fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    if (_messages.length > 2) return const SizedBox.shrink();
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _quickActions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final action = _quickActions[i];
          return GestureDetector(
            onTap: () => _sendMessage(action['msg']),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                action['label']!,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // Added bottom padding for iOS safe area
      decoration: BoxDecoration(
        color: AppColors.navBg.withValues(alpha: 0.8),
        border: Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  focusNode: _focusNode,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  maxLines: 4,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  cursorColor: AppColors.primaryLight,
                  decoration: InputDecoration(
                    hintText: 'Ask me anything about your studies...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    filled: true,
                    fillColor: AppColors.cardBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: AppColors.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: AppColors.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _isLoading ? null : () => _sendMessage(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    gradient: _isLoading
                        ? null
                        : const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                    color: _isLoading ? AppColors.cardBg : null,
                    shape: BoxShape.circle,
                    boxShadow: _isLoading ? [] : [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Icon(
                    _isLoading ? Icons.hourglass_top_rounded : Icons.send_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }
}

/// Animated typing dot
class _AnimatedDot extends StatefulWidget {
  final Duration delay;
  const _AnimatedDot({required this.delay});

  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(
      parent: _ctrl,
      curve: Interval(widget.delay.inMilliseconds / 600.0, 1.0, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 6, height: 6 + _anim.value * 4,
        decoration: BoxDecoration(
          color: Color.lerp(const Color(0xFF64748B), const Color(0xFF6C63FF), _anim.value),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
