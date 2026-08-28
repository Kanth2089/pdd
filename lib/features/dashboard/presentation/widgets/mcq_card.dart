import 'package:flutter/material.dart';

class McqCard extends StatefulWidget {
  final Map<String, dynamic> questionData;
  final int index;

  const McqCard({
    super.key,
    required this.questionData,
    required this.index,
  });

  @override
  State<McqCard> createState() => _McqCardState();
}

class _McqCardState extends State<McqCard> {
  String? _selectedOption;
  bool _showExplanation = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.questionData;
    final correctAnswer = q['correct_answer'] ?? '';
    final isCorrect = _selectedOption == correctAnswer;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    '${widget.index + 1}',
                    style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    q['question'] ?? 'Unknown Question',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...['A', 'B', 'C', 'D'].map((optionLetter) {
              final optionText = q['option_${optionLetter.toLowerCase()}'] ?? 'Option $optionLetter';
              
              Color? btnColor;
              if (_selectedOption != null) {
                if (optionLetter == correctAnswer) {
                  btnColor = Colors.green.withValues(alpha: 0.2);
                } else if (_selectedOption == optionLetter) {
                  btnColor = Colors.red.withValues(alpha: 0.2);
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: InkWell(
                  onTap: _selectedOption == null
                      ? () {
                          setState(() {
                            _selectedOption = optionLetter;
                            _showExplanation = true;
                          });
                        }
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: btnColor ?? Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedOption == optionLetter
                            ? (isCorrect ? Colors.green : Colors.red)
                            : (optionLetter == correctAnswer && _selectedOption != null
                                ? Colors.green
                                : Theme.of(context).dividerColor),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '$optionLetter.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _selectedOption == optionLetter
                                ? (isCorrect ? Colors.green : Colors.red)
                                : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(optionText),
                        ),
                        if (_selectedOption != null && optionLetter == correctAnswer)
                          const Icon(Icons.check_circle, color: Colors.green, size: 20),
                        if (_selectedOption == optionLetter && !isCorrect)
                          const Icon(Icons.cancel, color: Colors.red, size: 20),
                      ],
                    ),
                  ),
                ),
              );
            }),
            if (_showExplanation && q['explanation'] != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline, size: 18, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Explanation', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      q['explanation'],
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBadge(q['category'] ?? '', Colors.purple),
                _buildBadge(q['difficulty'] ?? '', _getDifficultyColor(q['difficulty'] ?? '')),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    if (text.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Color _getDifficultyColor(String diff) {
    final lower = diff.toLowerCase();
    if (lower.contains('easy')) return Colors.green;
    if (lower.contains('medium')) return Colors.orange;
    if (lower.contains('hard')) return Colors.red;
    return Colors.grey;
  }
}
