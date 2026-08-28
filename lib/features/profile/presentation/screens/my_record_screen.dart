import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/api_config.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class MyRecordScreen extends StatefulWidget {
  const MyRecordScreen({super.key});

  @override
  State<MyRecordScreen> createState() => _MyRecordScreenState();
}

class _MyRecordScreenState extends State<MyRecordScreen> {
  bool _isLoading = true;
  String? _error;
  int _loginsCount = 0;
  List<dynamic> _openedBooks = [];
  List<dynamic> _timetables = [];
  List<dynamic> _exams = [];
  List<dynamic> _weakSubjects = [];

  @override
  void initState() {
    super.initState();
    _fetchRecords();
  }

  Future<void> _fetchRecords() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      if (user == null) {
        setState(() {
          _error = "User not found";
          _isLoading = false;
        });
        return;
      }

      final dio = Dio();
      final response = await dio.get(
        '${ApiConfig.baseUrl}/user_records.php',
        queryParameters: {'user_id': user.uid},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['status'] == 'success') {
          setState(() {
            final rawLogins = data['logins_count'];
            if (rawLogins is int) {
              _loginsCount = rawLogins;
            } else {
              _loginsCount = int.tryParse(rawLogins?.toString() ?? '0') ?? 0;
            }
            _openedBooks = data['opened_books'] ?? [];
            _timetables = data['timetables'] ?? [];
            _exams = data['exams'] ?? [];
            _weakSubjects = data['weak_subjects'] ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = data['message'] ?? "Failed to load records";
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = "Server error ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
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
        title: const Text(
          "My Learning Record",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overview Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Icon(Icons.login, color: AppColors.primary, size: 28),
                                const SizedBox(height: 8),
                                Text(
                                  "$_loginsCount",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Text("Logins", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                            Column(
                              children: [
                                const Icon(Icons.book, color: AppColors.primary, size: 28),
                                const SizedBox(height: 8),
                                Text(
                                  "${_openedBooks.length}",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Text("Books Read", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                            Column(
                              children: [
                                const Icon(Icons.assignment, color: AppColors.primary, size: 28),
                                const SizedBox(height: 8),
                                Text(
                                  "${_exams.length}",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Text("Exams Taken", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Weak Areas Section
                      const Text(
                        "Weakness Areas Analysis",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      _weakSubjects.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                "No weak subjects identified yet! Keep up the good performance.",
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _weakSubjects.map((subject) {
                                return Chip(
                                  backgroundColor: AppColors.error.withValues(alpha: 0.1),
                                  side: BorderSide.none,
                                  label: Text(
                                    subject.toString(),
                                    style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                );
                              }).toList(),
                            ),
                      const SizedBox(height: 24),

                      // Exams Score Section
                      const Text(
                        "Exams Score History",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      _exams.isEmpty
                          ? const Text("No exams written yet.", style: TextStyle(color: AppColors.textSecondary))
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _exams.length,
                              itemBuilder: (context, index) {
                                final exam = _exams[index];
                                return Card(
                                  elevation: 0,
                                  margin: const EdgeInsets.only(bottom: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(color: AppColors.border),
                                  ),
                                  child: ListTile(
                                    title: Text(exam['subject'] ?? 'General Mock'),
                                    subtitle: Text("Date: ${exam['date']}"),
                                    trailing: Text(
                                      "${exam['score']} / ${exam['total']}",
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15),
                                    ),
                                  ),
                                );
                              },
                            ),
                      const SizedBox(height: 24),

                      // Scheduled Timetables Section
                      const Text(
                        "Timetables Schedules",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      _timetables.isEmpty
                          ? const Text("No timetables generated yet.", style: TextStyle(color: AppColors.textSecondary))
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _timetables.length,
                              itemBuilder: (context, index) {
                                final time = _timetables[index];
                                return ListTile(
                                  leading: const Icon(Icons.calendar_month, color: AppColors.primary),
                                  title: const Text("Timetable Generated/Updated"),
                                  subtitle: Text("Scheduled Date: $time"),
                                );
                              },
                            ),
                      const SizedBox(height: 24),

                      // Opened Books Section
                      const Text(
                        "Opened Books History",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      _openedBooks.isEmpty
                          ? const Text("No books opened yet.", style: TextStyle(color: AppColors.textSecondary))
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _openedBooks.length,
                              itemBuilder: (context, index) {
                                final book = _openedBooks[index];
                                return ListTile(
                                  leading: const Icon(Icons.menu_book, color: AppColors.primary),
                                  title: Text(book['title'] ?? 'Book'),
                                  subtitle: Text("Opened on: ${book['date']}"),
                                );
                              },
                            ),
                    ],
                  ),
                ),
    );
  }
}
