import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/api_config.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../exams/presentation/providers/exams_provider.dart';
import '../../../exams/domain/question_model.dart';
import '../../../exams/presentation/screens/cbt_exam_screen.dart';
import '../widgets/mcq_card.dart';

// ─── Chat Message Model ───────────────────────────────────────────────────────
class ChatMessage {
  final String text;
  final bool isUser;
  final String intent;
  final List<dynamic>? questions;
  final String? topic;
  final DateTime timestamp;
  final String? imageUrl;
  final File? localAttachment;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.intent = '',
    this.questions,
    this.topic,
    this.imageUrl,
    this.localAttachment,
  }) : timestamp = DateTime.now();
}

// ─── AI Chatbot Screen ────────────────────────────────────────────────────────
class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen>
    with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Dio _dio = Dio();

  bool _isLoading = false;
  late AnimationController _typingController;
  
  // Attachments
  File? _selectedFile;
  bool _isImage = false;
  
  // Voice & TTS
  final SpeechToText _speechToText = SpeechToText();
  // _speechEnabled is not used in the current UI
  bool _isListening = false;
  
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  
  // History sessions
  final List<Map<String, dynamic>> _sessions = [];

  // Selectors State
  bool _showSelectors = false;
  String _selectedCategory = 'Police SI';
  String _selectedSubject = 'General Knowledge';
  String _selectedDifficulty = 'Medium';
  String _selectedLanguage = 'English';
  int _selectedCount = 10;

  final List<String> _categories = ['Police SI', 'Police', 'Groups', 'Banking', 'Railway', 'School', 'College'];
  final List<String> _subjects = ['General Knowledge', 'Current Affairs', 'Aptitude', 'Reasoning', 'English', 'Mathematics', 'Computer Science', 'General Science'];
  final List<String> _difficulties = ['Easy', 'Medium', 'Hard'];
  final List<String> _languages = ['English', 'Telugu', 'Hindi', 'Tamil'];
  final List<int> _counts = [5, 10, 20, 50, 100];


  // Quick suggestions
  // _suggestions field removed (was declared but never used in UI)

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _messages.add(ChatMessage(
      text: "Hello! 👋 I'm your **AI Coach**.\n\n"
          "I am dedicated to helping you manage your studies. I can:\n"
          "• 📅 Create Study Timetables\n"
          "• 📝 Generate Practice MCQs\n"
          "• 📊 Track Your Progress\n"
          "• 🧠 Remember Weak Subjects\n\n"
          "Type anything below to start managing your studies! ✨",
      isUser: false,
      intent: 'GREETING',
    ));
    _initSpeech();
    _initTts();
  }


  void _initSpeech() async {
    await _speechToText.initialize();
    setState(() {});
  }

  void _startListening() async {
    await _speechToText.listen(onResult: (result) {
      setState(() {
        _controller.text = result.recognizedWords;
      });
    });
    setState(() => _isListening = true);
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() => _isListening = false);
  }

  void _initTts() {
    _flutterTts.setCompletionHandler(() {
      setState(() => _isSpeaking = false);
    });
  }

  Future<void> _speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
      return;
    }
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    setState(() => _isSpeaking = true);
    await _flutterTts.speak(text);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedFile = File(picked.path);
        _isImage = true;
      });
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (result.isNotEmpty) {
      setState(() {
        _selectedFile = File(result.single.path!);
        _isImage = false;
      });
    }
  }

  @override
  void dispose() {
    _typingController.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }



  // ── Send Message & Recursive Batching ──────────────────────────────────────────
  Future<void> _sendMessage(String text, {int offset = 0, int? overrideTotal, List<dynamic>? accumulatedQs, String? imgUrl, String? extText}) async {
    if (offset == 0 && (text.trim().isEmpty && _selectedFile == null) || _isLoading) return;

    final attach = _selectedFile;
    // Capture authProvider before any async calls to avoid BuildContext across async gaps
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.uid ?? 0;
    final sessionId = 'flutter_session_${authProvider.currentUser?.uid ?? "guest"}';
    if (offset == 0) {
      setState(() {
        _messages.add(ChatMessage(text: text, isUser: true, localAttachment: attach));
        _isLoading = true;
        _selectedFile = null;
      });
      _controller.clear();
      _scrollToBottom();
    } else {
      // We are in a recursive call. Update the loading message if possible, or just keep spinning.
    }

    try {
      String imageUrl = imgUrl ?? '';
      String extractedText = extText ?? '';

      if (attach != null && offset == 0) {
        final formData = FormData.fromMap({
          'file': await MultipartFile.fromFile(attach.path, filename: p.basename(attach.path)),
        });
        final uploadRes = await _dio.post('${ApiConfig.baseUrl}/chat_upload.php', data: formData);
        if (uploadRes.statusCode == 200 && uploadRes.data['success'] == true) {
          if (uploadRes.data['type'] == 'image') {
            imageUrl = uploadRes.data['url'] ?? '';
          } else {
            extractedText = uploadRes.data['extracted_text'] ?? '';
          }
        } else {
          _addErrorMsg('Failed to upload file.');
          setState(() => _isLoading = false);
          return;
        }
      }

      final reqData = {
        'message': _showSelectors 
            ? '$text (Category: $_selectedCategory, Subject: $_selectedSubject, Difficulty: $_selectedDifficulty, Language: $_selectedLanguage, Quantity: $_selectedCount)'
            : text,
        'userId': userId,
        'sessionId': sessionId,
        'image_url': imageUrl,
        'extracted_text': extractedText,
        'offset': offset,
        'batch_size': 25,
        'category': _showSelectors ? _selectedCategory : null,
        'subject': _showSelectors ? _selectedSubject : null,
        'difficulty': _showSelectors ? _selectedDifficulty : null,
        'language': _showSelectors ? _selectedLanguage : null,
        'total_requested': overrideTotal ?? (_showSelectors ? _selectedCount : null),
      };

      final response = await _dio.post(
        '${ApiConfig.baseUrl}/ai_chat.php',
        data: reqData,
        options: Options(
          headers: {'Content-Type': 'application/json'},
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 15),
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['success'] == true) {
          final reply        = data['reply'] as String? ?? '';
          final questionsList = data['questions'] as List<dynamic>? ?? [];
          final topic        = data['topic'] as String?;
          final intent       = data['intent'] as String? ?? 'DOUBT';
          
          final nextOffset = data['next_offset'] as int? ?? 0;
          final totalRequested = data['total_requested'] as int? ?? 0;
          
          List<dynamic> combinedQs = accumulatedQs ?? [];
          combinedQs.addAll(questionsList);
          
          if (nextOffset < totalRequested && intent == 'EXAM' && nextOffset > offset) {
             // Fetch next batch recursively!
             // Don't disable loading yet.
             await _sendMessage(text, offset: nextOffset, overrideTotal: totalRequested, accumulatedQs: combinedQs, imgUrl: imageUrl, extText: extractedText);
             return; // Stop current frame since recursion handles the final state
          } else {
             // We are done!
             setState(() {
               _messages.add(ChatMessage(
                 text: reply, // The final reply contains "X Questions Generated Successfully."
                 isUser: false,
                 intent: intent,
                 questions: combinedQs.isNotEmpty ? combinedQs : null,
                 topic: topic,
               ));
             });
          }
        } else {
          _addErrorMsg(data['reply'] ?? 'Something went wrong.');
        }
      } else {
        _addErrorMsg('Failed to connect. Please try again.');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionTimeout) {
        _addErrorMsg('⏱️ Request timed out. Please try again.');
      } else {
        _addErrorMsg('🔌 Connection error. Make sure the server is running.');
      }
    } catch (e) {
      _addErrorMsg('❌ Unexpected error: $e');
    } finally {
      if (offset == 0 || accumulatedQs != null) {
         setState(() => _isLoading = false);
      }
      _scrollToBottom();
    }
  }

  void _addErrorMsg(String msg) {
    setState(() {
      _messages.add(ChatMessage(text: msg, isUser: false, intent: ''));
    });
  }

  // ── Launch CBT Exam ─────────────────────────────────────────────────────────
  void _launchExam(List<dynamic> rawQuestions, String title) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.uid ?? 'guest_user';

    final List<QuestionModel> customQs = rawQuestions.map((q) {
      final letters  = ['A', 'B', 'C', 'D'];
      final correct  = q['correct_answer'].toString().trim().toUpperCase();
      final idx      = letters.indexOf(correct);

      return QuestionModel(
        id: UniqueKey().toString(),
        category: q['category'] ?? 'General',
        subject: q['subject'] ?? 'General',
        topic: q['topic'] ?? 'General',
        difficulty: q['difficulty'] ?? 'Medium',
        questionEn: q['question'] ?? '',
        questionTe: q['question'] ?? '',
        optionsEn: [q['option_a'] ?? '', q['option_b'] ?? '', q['option_c'] ?? '', q['option_d'] ?? ''],
        optionsTe: [q['option_a'] ?? '', q['option_b'] ?? '', q['option_c'] ?? '', q['option_d'] ?? ''],
        correctOptionIndex: idx != -1 ? idx : 0,
        explanationEn: q['explanation'] ?? '',
        explanationTe: q['explanation'] ?? '',
      );
    }).toList();

    Provider.of<ExamsProvider>(context, listen: false)
        .startCustomExam(customQs, title, userId);

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CbtExamScreen(categoryName: title)),
    );
  }

  // ── Markdown Text Builder ───────────────────────────────────────────────────
  Widget _buildMarkdown(String text, {bool isUser = false}) {
    final textColor = isUser ? Colors.white : const Color(0xFFE2E8F0);
    final boldColor = isUser ? Colors.white : Colors.white;

    final lines = text.split('\n');
    final widgets = <Widget>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (line.startsWith('### ') || line.startsWith('## ')) {
        final content = line.startsWith('### ')
            ? line.substring(4)
            : line.substring(3);
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 3),
          child: Text(
            content,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: isUser ? Colors.white : const Color(0xFFC4B5FD),
            ),
          ),
        ));
      } else if (line.startsWith('> ')) {
        widgets.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isUser
                ? Colors.white.withValues(alpha: 0.15)
                : AppColors.primary.withValues(alpha: 0.08),
            border: Border(
              left: BorderSide(
                color: isUser ? Colors.white54 : AppColors.primary,
                width: 3,
              ),
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Text(
            line.substring(2),
            style: TextStyle(
              fontStyle: FontStyle.italic,
              fontSize: 13,
              color: isUser ? Colors.white70 : const Color(0xFF94A3B8),
            ),
          ),
        ));
      } else if (line.startsWith('- ') || line.startsWith('• ') ||
          RegExp(r'^\d+\. ').hasMatch(line)) {
        final content = line.startsWith('- ')
            ? line.substring(2)
            : line.startsWith('• ')
                ? line.substring(2)
                : line.replaceFirst(RegExp(r'^\d+\. '), '');
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              Expanded(child: _buildInlineText(content, textColor, boldColor)),
            ],
          ),
        ));
      } else if (line.isNotEmpty) {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: _buildInlineText(line, textColor, boldColor),
        ));
      } else {
        widgets.add(const SizedBox(height: 6));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildInlineText(String text, Color textColor, Color boldColor) {
    final boldRegex = RegExp(r'\*\*(.*?)\*\*');
    final spans = <TextSpan>[];
    int last = 0;

    for (final match in boldRegex.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: TextStyle(fontWeight: FontWeight.w700, color: boldColor),
      ));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }

    return Text.rich(
      TextSpan(children: spans, style: TextStyle(fontSize: 13.5, height: 1.6, color: textColor)),
    );
  }

  // ── Selectors UI Builders ───────────────────────────────────────────────────
  Widget _buildDropdown(String label, List<String> items, String value, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBg.withValues(alpha: 0.1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: const Color(0xFF0F1628),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 16),
          style: const TextStyle(color: Colors.white, fontSize: 12),
          onChanged: onChanged,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        ),
      ),
    );
  }

  // ── Intent Badge ────────────────────────────────────────────────────────────
  Widget _buildIntentBadge(String intent) {
    final config = {
      'GREETING': {'color': AppColors.primary, 'label': 'Greeting'},
      'DOUBT':    {'color': AppColors.primary, 'label': 'Explanation'},
      'EXAM':     {'color': const Color(0xFF10B981), 'label': 'Exam Mode'},
      'MATH':     {'color': const Color(0xFFF59E0B), 'label': 'Math'},
      'CODING':   {'color': const Color(0xFF60A5FA), 'label': 'Code'},
    };
    final c = config[intent];
    if (c == null || intent.isEmpty) return const SizedBox.shrink();
    final col = c['color'] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: col.withValues(alpha: 0.3)),
      ),
      child: Text(
        (c['label'] as String).toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: col,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // ── Typing Indicator ────────────────────────────────────────────────────────
  Widget _buildTypingIndicator() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _botAvatar(),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1628),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) => AnimatedBuilder(
              animation: _typingController,
              builder: (_, __) {
                final progress = (_typingController.value + i * 0.2) % 1.0;
                final scale = 0.6 + 0.4 * (progress < 0.5 ? progress * 2 : (1 - progress) * 2);
                return Container(
                  margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.4 + 0.6 * scale),
                    shape: BoxShape.circle,
                  ),
                  transform: Matrix4.diagonal3Values(scale, scale, 1.0),
                );
              },
            )),
          ),
        ),
        const SizedBox(width: 8),
        Text('AI is thinking...', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    );
  }

  Widget _botAvatar() => Container(
    width: 34, height: 34,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.primary, const Color(0xFF8B5CF6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      shape: BoxShape.circle,
    ),
    child: const Center(child: Text('🤖', style: TextStyle(fontSize: 16))),
  );

  Widget _userAvatar() => Container(
    width: 34, height: 34,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      shape: BoxShape.circle,
    ),
    child: const Center(child: Text('👤', style: TextStyle(fontSize: 16))),
  );

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07091A),
      drawer: Drawer(
        backgroundColor: const Color(0xFF0F1628),
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF07091A)),
              child: Center(
                child: Text('Chat Sessions', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add, color: Colors.white),
              title: const Text('New Chat', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _clearChat();
              },
            ),
            const Divider(color: Colors.white24),
            Expanded(
              child: ListView.builder(
                itemCount: _sessions.length,
                itemBuilder: (context, index) {
                  final s = _sessions[index];
                  return ListTile(
                    leading: const Icon(Icons.chat_bubble_outline, color: Colors.white54, size: 18),
                    title: Text(s['title'] ?? 'Session', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    onTap: () {
                      // load session logic
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
          // ── Chat Feed ──────────────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildTypingIndicator(),
                  );
                }
                final msg = _messages[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _buildMessageRow(msg),
                );
              },
            ),
          ),

          // ── Suggestion Chips Removed ────────────────────────────────────────

          // ── Selectors UI ──────────────────────────────────────────────────
          if (_showSelectors)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFF0F1628),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildDropdown('Category', _categories, _selectedCategory, (v) => setState(() => _selectedCategory = v!)),
                  _buildDropdown('Subject', _subjects, _selectedSubject, (v) => setState(() => _selectedSubject = v!)),
                  _buildDropdown('Difficulty', _difficulties, _selectedDifficulty, (v) => setState(() => _selectedDifficulty = v!)),
                  _buildDropdown('Language', _languages, _selectedLanguage, (v) => setState(() => _selectedLanguage = v!)),
                  _buildDropdown('Count', _counts.map((e) => e.toString()).toList(), _selectedCount.toString(), (v) => setState(() => _selectedCount = int.parse(v!))),
                ],
              ),
            ),

          // ── Input Bar ─────────────────────────────────────────────────────
          if (_selectedFile != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: const Color(0xFF0F1628),
              child: Row(
                children: [
                  Icon(_isImage ? Icons.image : Icons.insert_drive_file, color: Colors.white, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p.basename(_selectedFile!.path),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => setState(() => _selectedFile = null),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: BoxDecoration(
              color: const Color(0xFF07091A),
              border: Border(top: BorderSide(color: AppColors.cardBg.withValues(alpha: 0.06))),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.tune, color: Colors.white70),
                  tooltip: 'Selectors',
                  onPressed: () {
                    setState(() {
                      _showSelectors = !_showSelectors;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.white70),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: const Color(0xFF0F1628),
                      builder: (context) => SafeArea(
                        child: Wrap(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.image, color: Colors.white),
                              title: const Text('Image', style: TextStyle(color: Colors.white)),
                              onTap: () { Navigator.pop(context); _pickImage(); },
                            ),
                            ListTile(
                              leading: const Icon(Icons.picture_as_pdf, color: Colors.white),
                              title: const Text('Document', style: TextStyle(color: Colors.white)),
                              onTap: () { Navigator.pop(context); _pickFile(); },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B), // Dark navy
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF6366F1), width: 1.5), // Visible purple/blue border
                    ),
                    child: TextField(
                      controller: _controller,
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      maxLines: 4,
                      minLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'Type your request here...',
                        hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13), // Visible light grey
                        border: InputBorder.none,
                        filled: true,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _isListening ? _stopListening : _startListening,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: _isListening ? Colors.redAccent : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendMessage(_controller.text),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      gradient: _isLoading
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      color: _isLoading ? Colors.grey[800] : null,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: _isLoading ? [] : [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 10, offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Icon(
                      _isLoading ? Icons.hourglass_empty_rounded : Icons.send_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildMessageRow(ChatMessage msg) {
    return Row(
      mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!msg.isUser) ...[
          _botAvatar(),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Intent badge
              if (!msg.isUser && msg.intent.isNotEmpty) _buildIntentBadge(msg.intent),

              // Bubble
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                decoration: BoxDecoration(
                  gradient: msg.isUser
                      ? const LinearGradient(
                          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: msg.isUser ? null : const Color(0xFF0F1628),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(msg.isUser ? 18 : 4),
                    bottomRight: Radius.circular(msg.isUser ? 4 : 18),
                  ),
                  border: msg.isUser
                      ? null
                      : Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
                  boxShadow: [
                    BoxShadow(
                      color: msg.isUser
                          ? AppColors.primary.withValues(alpha: 0.25)
                          : Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    if (msg.localAttachment != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: msg.localAttachment!.path.endsWith('.jpg') || msg.localAttachment!.path.endsWith('.png') || msg.localAttachment!.path.endsWith('.jpeg')
                            ? Image.file(msg.localAttachment!, height: 120, fit: BoxFit.cover)
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.insert_drive_file, color: Colors.white, size: 20),
                                  const SizedBox(width: 4),
                                  Text(p.basename(msg.localAttachment!.path), style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ],
                              ),
                      ),
                    if (msg.text.isNotEmpty)
                      _buildMarkdown(msg.text, isUser: msg.isUser),
                  ],
                ),
              ),

              // CBT Launch button and MCQ Cards
              if (!msg.isUser && msg.questions != null && msg.questions!.isNotEmpty) ...[
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _launchExam(msg.questions!, msg.topic ?? 'AI Practice'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    elevation: 4,
                    shadowColor: const Color(0xFF10B981).withValues(alpha: 0.5),
                  ),
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
                  label: const Text('🚀 Start CBT Exam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
                const SizedBox(height: 8),
                Column(
                  children: List.generate(msg.questions!.length, (index) {
                    return McqCard(
                      questionData: msg.questions![index] as Map<String, dynamic>,
                      index: index,
                    );
                  }),
                ),
              ],

              // Timestamp and TTS
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${msg.timestamp.hour.toString().padLeft(2,'0')}:${msg.timestamp.minute.toString().padLeft(2,'0')}',
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                    if (!msg.isUser)
                      IconButton(
                        icon: const Icon(Icons.volume_up, size: 14, color: Colors.grey),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => _speak(msg.text),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (msg.isUser) ...[
          const SizedBox(width: 8),
          _userAvatar(),
        ],
      ],
    );
  }

  Future<void> _clearChat() async {
    try {
      await _dio.post(
        '${ApiConfig.baseUrl}/ai_chat.php',
        data: {'action': 'clear', 'message': 'clear'},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
    } catch (_) {}

    setState(() {
      _messages.clear();
      _messages.add(ChatMessage(
        text: '🧠 Memory cleared! Starting fresh.\n\nType a command to create a timetable, get MCQs, or view progress.',
        isUser: false,
        intent: 'GREETING',
      ));
    });
  }
}
