import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/language_selector.dart';

class AdminAddQuestionScreen extends StatefulWidget {
  final Map<String, dynamic>? questionToEdit;
  const AdminAddQuestionScreen({super.key, this.questionToEdit});

  @override
  State<AdminAddQuestionScreen> createState() => _AdminAddQuestionScreenState();
}

class _AdminAddQuestionScreenState extends State<AdminAddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedCategory = 'Police';
  String _selectedSubject = 'General';
  
  final _questionEnController = TextEditingController();
  final List<TextEditingController> _optionsEnControllers = List.generate(4, (_) => TextEditingController());
  int _correctOptionIndex = 0;
  final _explanationEnController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.questionToEdit != null) {
      final q = widget.questionToEdit!;
      _selectedCategory = q['category'] ?? 'Police';
      _selectedSubject = q['subject'] ?? 'General';
      _questionEnController.text = q['question'] ?? '';
      _explanationEnController.text = q['explanation'] ?? '';
      
      _optionsEnControllers[0].text = q['option_a'] ?? '';
      _optionsEnControllers[1].text = q['option_b'] ?? '';
      _optionsEnControllers[2].text = q['option_c'] ?? '';
      _optionsEnControllers[3].text = q['option_d'] ?? '';
      
      String correct = (q['correct_answer'] ?? 'A').toString().toUpperCase();
      if (correct == 'A') { _correctOptionIndex = 0; }
      else if (correct == 'B') { _correctOptionIndex = 1; }
      else if (correct == 'C') { _correctOptionIndex = 2; }
      else if (correct == 'D') { _correctOptionIndex = 3; }
    }
  }

  @override
  void dispose() {
    _questionEnController.dispose();
    for (var c in _optionsEnControllers) { c.dispose(); }
    _explanationEnController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    String correctStr = 'A';
    if (_correctOptionIndex == 1) { correctStr = 'B'; }
    else if (_correctOptionIndex == 2) { correctStr = 'C'; }
    else if (_correctOptionIndex == 3) { correctStr = 'D'; }

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/admin_add_question.php');
      final Map<String, dynamic> body = {
        'admin_key': 'admin_uid_20',
        'category': _selectedCategory,
        'subject': _selectedSubject,
        'question': _questionEnController.text.trim(),
        'option_a': _optionsEnControllers[0].text.trim(),
        'option_b': _optionsEnControllers[1].text.trim(),
        'option_c': _optionsEnControllers[2].text.trim(),
        'option_d': _optionsEnControllers[3].text.trim(),
        'correct_answer': correctStr,
        'explanation': _explanationEnController.text.trim(),
        'language': 'English'
      };
      
      if (widget.questionToEdit != null) {
        body['id'] = widget.questionToEdit!['id'];
      }

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        throw Exception('Server returned an invalid response. Please try again.');
      }

      if (data['success'] == true || data['status'] == 'success') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Success'), backgroundColor: AppColors.success),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Failed'), backgroundColor: AppColors.error),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final List<String> categories = [
      'Police',
      'Banking',
      'Railway',
      'SSC',
      'Groups',
      'TSPSC',
      'APPSC',
      'UPSC',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.questionToEdit != null ? "Edit Question" : loc.translate('add_question'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        actions: const [LanguageSelector(isCompact: true), SizedBox(width: 12)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Category Selector
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: "Exam Category",
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        dropdownColor: AppColors.cardBg,
                        items: categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(cat, style: const TextStyle(color: AppColors.textPrimary)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedCategory = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // English Question
                      TextFormField(
                        controller: _questionEnController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: "Question Text",
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        maxLines: 2,
                        validator: (val) =>
                            val == null || val.isEmpty ? "Required" : null,
                      ),
                      const Divider(height: 32, color: AppColors.border),

                      // 4 Options English
                      const Text(
                        "Options",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(4, (index) {
                        final label = String.fromCharCode(65 + index);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: TextFormField(
                            controller: _optionsEnControllers[index],
                            style: const TextStyle(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              labelText: "Option $label",
                              labelStyle: const TextStyle(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                            ),
                            validator: (val) => val == null || val.isEmpty
                                ? "Required"
                                : null,
                          ),
                        );
                      }),

                      const Divider(height: 32, color: AppColors.border),

                      // Correct Option Index selector
                      DropdownButtonFormField<int>(
                        initialValue: _correctOptionIndex,
                        decoration: InputDecoration(
                          labelText: "Correct Option Key",
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        dropdownColor: AppColors.cardBg,
                        items: const [
                          DropdownMenuItem(
                            value: 0,
                            child: Text("Option A", style: TextStyle(color: AppColors.textPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text("Option B", style: TextStyle(color: AppColors.textPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text("Option C", style: TextStyle(color: AppColors.textPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 3,
                            child: Text("Option D", style: TextStyle(color: AppColors.textPrimary)),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _correctOptionIndex = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // English Explanation
                      TextFormField(
                        controller: _explanationEnController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: "Explanation",
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        maxLines: 2,
                        validator: (val) =>
                            val == null || val.isEmpty ? "Required" : null,
                      ),
                      const SizedBox(height: 24),

                      // Save Button
                      ElevatedButton(
                        onPressed: _isSaving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.0,
                                ),
                              )
                            : Text(loc.translate('save'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
