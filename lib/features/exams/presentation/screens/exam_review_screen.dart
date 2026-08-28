import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/language_provider.dart';
import '../providers/exams_provider.dart';

class ExamReviewScreen extends StatelessWidget {
  const ExamReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final examsProvider = Provider.of<ExamsProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    final isTelugu = langProvider.currentLanguageCode == 'te';

    final result = examsProvider.lastResult;
    final questions = examsProvider.questions;
    final userAnswers = result?.userAnswers ?? {};

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isTelugu ? "సమాధానాల సమీక్ష" : "Review Answers",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: questions.isEmpty
            ? const Center(
                child: Text(
                  "No questions to review.",
                  style: TextStyle(color: Colors.white70),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final question = questions[index];
                  final selectedOption = userAnswers[question.id];
                  final correctOption = question.correctOptionIndex;

                  final questionText = isTelugu && question.questionTe.isNotEmpty
                      ? question.questionTe
                      : question.questionEn;

                  final options = isTelugu && question.optionsTe.isNotEmpty
                      ? question.optionsTe
                      : question.optionsEn;

                  final explanation = isTelugu && question.explanationTe.isNotEmpty
                      ? question.explanationTe
                      : question.explanationEn;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B).withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBg.withValues(alpha: 0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${index + 1}. ",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                questionText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Options
                        ...List.generate(options.length, (optIdx) {
                          final isSelected = selectedOption == optIdx;
                          final isCorrect = correctOption == optIdx;

                          Color tileColor = Colors.transparent;
                          Color borderColor = Colors.white.withValues(alpha: 0.08);
                          Color textColor = Colors.white70;
                          Widget? trailingIcon;

                          if (isCorrect) {
                            tileColor = Colors.green.withValues(alpha: 0.12);
                            borderColor = Colors.greenAccent.withValues(alpha: 0.4);
                            textColor = Colors.greenAccent;
                            trailingIcon = const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20);
                          } else if (isSelected) {
                            tileColor = Colors.red.withValues(alpha: 0.12);
                            borderColor = Colors.redAccent.withValues(alpha: 0.4);
                            textColor = Colors.redAccent;
                            trailingIcon = const Icon(Icons.cancel, color: Colors.redAccent, size: 20);
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: tileColor,
                              border: Border.all(color: borderColor),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              title: Text(
                                options[optIdx],
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: isSelected || isCorrect ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              trailing: trailingIcon,
                            ),
                          );
                        }),

                        // Explanation Section
                        if (explanation.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.cardBg.withValues(alpha: 0.05)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.info_outline, color: Color(0xFF818CF8), size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      isTelugu ? "వివరణ" : "Explanation",
                                      style: const TextStyle(
                                        color: Color(0xFF818CF8),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  explanation,
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
