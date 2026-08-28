import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/exams_service.dart';
import '../providers/exams_provider.dart';
import 'cbt_exam_screen.dart';

class CategoryExamsScreen extends StatefulWidget {
  final String categoryName;

  const CategoryExamsScreen({super.key, required this.categoryName});

  @override
  State<CategoryExamsScreen> createState() => _CategoryExamsScreenState();
}

class _CategoryExamsScreenState extends State<CategoryExamsScreen> {
  final ExamsService _examsService = ExamsService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _exams = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  Future<void> _loadExams() async {
    try {
      final exams = await _examsService.getExamsByCategory(widget.categoryName);
      setState(() {
        _exams = exams;
        _isLoading = false;
        if (exams.isEmpty) {
          _errorMessage = "No exams available for this category.";
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = "Unable to load exams.\nPlease check the server connection.";
      });
    }
  }

  void _showStartOptions(BuildContext context, int examId, String examName) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.uid ?? 'guest_user';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Start $examName', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.list_alt_rounded, color: AppColors.primary),
              title: const Text('Practice All Questions'),
              subtitle: const Text('Review all available questions sequentially.'),
              onTap: () {
                Navigator.pop(context);
                Provider.of<ExamsProvider>(context, listen: false)
                    .startExam(examId, widget.categoryName, userId, isRandom: false, limit: 100);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => CbtExamScreen(categoryName: examName)),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.shuffle_rounded, color: AppColors.primary),
              title: const Text('Random 20 Questions'),
              subtitle: const Text('Simulate a quick exam with 20 random questions.'),
              onTap: () {
                Navigator.pop(context);
                Provider.of<ExamsProvider>(context, listen: false)
                    .startExam(examId, widget.categoryName, userId, isRandom: true, limit: 20);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => CbtExamScreen(categoryName: examName)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.categoryName.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Loading exams..."),
                ],
              ))
            : _errorMessage != null
                ? Center(child: Text(_errorMessage!, textAlign: TextAlign.center))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    itemCount: _exams.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final exam = _exams[index];
                      return InkWell(
                        onTap: () => _showStartOptions(context, int.parse(exam['id'].toString()), exam['exam_name']),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.description_rounded,
                                  size: 28,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  exam['exam_name'],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: AppColors.textSecondary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
