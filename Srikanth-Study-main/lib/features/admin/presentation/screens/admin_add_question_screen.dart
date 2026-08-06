import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../exams/data/exams_service.dart';
import '../../../exams/domain/question_model.dart';

class AdminAddQuestionScreen extends StatefulWidget {
  final QuestionModel? questionToEdit;
  const AdminAddQuestionScreen({super.key, this.questionToEdit});

  @override
  State<AdminAddQuestionScreen> createState() => _AdminAddQuestionScreenState();
}

class _AdminAddQuestionScreenState extends State<AdminAddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _examsService = ExamsService();

  String _selectedCategory = 'Police';

  // Controller fields
  final _questionEnController = TextEditingController();

  final List<TextEditingController> _optionsEnControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  int _correctOptionIndex = 0;

  final _explanationEnController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.questionToEdit != null) {
      _selectedCategory = widget.questionToEdit!.category;
      _questionEnController.text = widget.questionToEdit!.questionEn;
      _correctOptionIndex = widget.questionToEdit!.correctOptionIndex;
      _explanationEnController.text = widget.questionToEdit!.explanationEn;
      
      for (int i = 0; i < 4; i++) {
        if (i < widget.questionToEdit!.optionsEn.length) {
          _optionsEnControllers[i].text = widget.questionToEdit!.optionsEn[i];
        }
      }
    }
  }

  @override
  void dispose() {
    _questionEnController.dispose();
    for (var c in _optionsEnControllers) {
      c.dispose();
    }
    _explanationEnController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final newQuestion = QuestionModel(
      id: widget.questionToEdit?.id ?? 'q_${const Uuid().v4()}',
      category: _selectedCategory,
      subject: 'General',
      topic: 'General',
      difficulty: 'Medium',
      questionEn: _questionEnController.text.trim(),
      questionTe: '',
      optionsEn: _optionsEnControllers.map((c) => c.text.trim()).toList(),
      optionsTe: const <String>[],
      correctOptionIndex: _correctOptionIndex,
      explanationEn: _explanationEnController.text.trim(),
      explanationTe: '',
    );

    try {
      if (widget.questionToEdit != null) {
        await _examsService.editQuestion(newQuestion);
      } else {
        await _examsService.addQuestion(newQuestion);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.questionToEdit != null ? "Question updated successfully!" : "Question added successfully!"),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        dropdownColor: Colors.white,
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
                        decoration: InputDecoration(
                          labelText: "Question Text",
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
                            decoration: InputDecoration(
                              labelText: "Option $label",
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        dropdownColor: Colors.white,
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
                        decoration: InputDecoration(
                          labelText: "Explanation",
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
