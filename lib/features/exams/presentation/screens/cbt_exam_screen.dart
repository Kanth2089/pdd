import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/exams_provider.dart';
import 'exam_result_screen.dart';

class CbtExamScreen extends StatelessWidget {
  final String categoryName;

  const CbtExamScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final examsProvider = Provider.of<ExamsProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.currentUser?.uid ?? 'guest_user';

    final questions = examsProvider.questions;
    final currentIdx = examsProvider.currentIndex;
    final isLastQuestion = currentIdx == questions.length - 1;

    if (examsProvider.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Loading questions...", style: TextStyle(color: AppColors.textPrimary)),
            ],
          ),
        ),
      );
    }

    if (examsProvider.errorMessage != null && questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(categoryName),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              examsProvider.errorMessage!,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (questions.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text("No questions loaded.")),
      );
    }

    final question = questions[currentIdx];
    final selectedOption = examsProvider.selectedAnswers[question.id];

    // Select text language based on current app locale (assuming English for design mockup)
    final questionText = question.questionEn;
    final options = question.optionsEn;

    final progress = (currentIdx + 1) / questions.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final exit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Exit Exam?"),
            content: const Text("Are you sure you want to exit? Your progress will be lost."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  examsProvider.resetExam();
                  Navigator.of(context).pop(true);
                },
                child: const Text("Exit", style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        );
        if (exit == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () async {
              final shouldPop = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Exit Exam?"),
                  content: const Text("Are you sure you want to exit? Your progress will be lost."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        examsProvider.resetExam();
                        Navigator.of(context).pop(true);
                      },
                      child: const Text("Exit", style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              );
              if (shouldPop == true && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            "$categoryName Quiz",
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          centerTitle: true,
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  examsProvider.formattedTime,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress Section
                Text(
                  "Question ${currentIdx + 1} of ${questions.length}",
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.border,
                    color: AppColors.primary,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 32),

                // Question Text
                Text(
                  questionText,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // Options
                Expanded(
                  child: ListView.separated(
                    itemCount: options.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, idx) {
                      final isSelected = selectedOption == idx;

                      return GestureDetector(
                        onTap: () {
                          if (selectedOption == null) {
                            examsProvider.selectOption(question.id, idx);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? (idx == question.correctOptionIndex ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1))
                                : (selectedOption != null && idx == question.correctOptionIndex) 
                                    ? AppColors.success.withValues(alpha: 0.1) 
                                    : AppColors.cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? (idx == question.correctOptionIndex ? AppColors.success : AppColors.error)
                                  : (selectedOption != null && idx == question.correctOptionIndex) 
                                      ? AppColors.success 
                                      : AppColors.border,
                              width: (isSelected || (selectedOption != null && idx == question.correctOptionIndex)) ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected 
                                        ? (idx == question.correctOptionIndex ? AppColors.success : AppColors.error)
                                        : (selectedOption != null && idx == question.correctOptionIndex) 
                                            ? AppColors.success 
                                            : AppColors.textSecondary,
                                    width: 2,
                                  ),
                                ),
                                child: (isSelected || (selectedOption != null && idx == question.correctOptionIndex))
                                    ? Center(
                                        child: Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: (idx == question.correctOptionIndex) ? AppColors.success : AppColors.error,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  options[idx],
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: (isSelected || (selectedOption != null && idx == question.correctOptionIndex)) ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                if (selectedOption != null)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedOption == question.correctOptionIndex ? "Correct!" : "Incorrect!",
                          style: TextStyle(
                            color: selectedOption == question.correctOptionIndex ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          question.explanationEn,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 26,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (isLastQuestion) {
                        _showSubmitDialog(context, examsProvider, userId);
                      } else {
                        examsProvider.nextQuestion();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                    ),
                    child: Text(
                      isLastQuestion ? 'Submit Exam' : 'Next Question',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSubmitDialog(
    BuildContext context,
    ExamsProvider examsProvider,
    String userId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Submit Exam?"),
        content: Text(
          "You have answered ${examsProvider.selectedAnswers.length} out of ${examsProvider.questions.length} questions.\nAre you sure you want to submit?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // pop dialog
              await examsProvider.submitExam(userId);

              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ExamResultScreen()),
                );
              }
            },
            child: const Text(
              "Submit",
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
