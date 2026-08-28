import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';

class AdminUserActivityScreen extends StatefulWidget {
  final int userId;
  final String userName;
  final String userEmail;

  const AdminUserActivityScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<AdminUserActivityScreen> createState() => _AdminUserActivityScreenState();
}

class _AdminUserActivityScreenState extends State<AdminUserActivityScreen> {
  Map<String, dynamic>? _profile;
  List<dynamic> _activityLogs = [];
  List<dynamic> _examAttempts = [];
  Map<String, dynamic>? _subjectPerformance;
  
  bool _isLoading = true;
  String _error = '';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchActivity();
  }

  Future<void> _fetchActivity() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/admin_user_activity.php').replace(
        queryParameters: {
          'admin_key': 'admin_uid_20',
          'user_id': widget.userId.toString(),
          'type': _selectedFilter,
        },
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          if (mounted) {
            setState(() {
              _profile = data['profile'];
              _activityLogs = data['activity_logs'] ?? [];
              _examAttempts = data['exam_attempts'] ?? [];
              _subjectPerformance = data['subject_performance'];
            });
          }
        } else {
          if (mounted) setState(() => _error = data['message'] ?? 'Failed to load activity');
        }
      } else {
        if (mounted) setState(() => _error = 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy hh:mm a').format(date);
    } catch (_) {
      return dateStr;
    }
  }
  
  IconData _getIconForType(String type) {
    switch(type.toLowerCase()) {
      case 'login': return Icons.login;
      case 'logout': return Icons.logout;
      case 'book': return Icons.menu_book;
      case 'timetable': return Icons.calendar_today;
      case 'exam': return Icons.assignment;
      case 'profile': return Icons.person;
      default: return Icons.info_outline;
    }
  }
  
  Color _getColorForType(String type) {
     switch(type.toLowerCase()) {
      case 'login': return Colors.green;
      case 'logout': return Colors.grey;
      case 'book': return AppColors.accentPurple;
      case 'timetable': return AppColors.accentOrange;
      case 'exam': return AppColors.accentBlue;
      default: return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("User Activity", style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(widget.userName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: _fetchActivity,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                      const SizedBox(height: 16),
                      Text('Error: $_error', style: const TextStyle(color: AppColors.error)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _fetchActivity, child: const Text("Retry"))
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Card
                      if (_profile != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                                    radius: 24,
                                    child: Text(widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : 'U', 
                                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 20)),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(widget.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
                                        Text(widget.userEmail, style: const TextStyle(color: AppColors.textSecondary)),
                                        if (_profile!['phone'] != null)
                                          Text(_profile!['phone'], style: const TextStyle(color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24, color: AppColors.border),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildStatColumn("Registered", _formatDate(_profile!['registered_at']).split(' ')[0]),
                                  _buildStatColumn("Total Logins", _profile!['total_logins'].toString()),
                                  _buildStatColumn("Time in App", _profile!['time_spent']?.toString() ?? '0m'),
                                  _buildStatColumn("Last Active", _formatDate(_profile!['last_active'])),
                                ],
                              ),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Filters
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['all', 'login', 'book', 'exam', 'timetable'].map((filter) {
                            final isSelected = _selectedFilter == filter;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter.toUpperCase()),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedFilter = filter);
                                    _fetchActivity();
                                  }
                                },
                                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                                labelStyle: TextStyle(
                                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Activity Timeline
                      const Text("Recent Activity Timeline", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                      const SizedBox(height: 12),
                      
                      if (_activityLogs.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(child: Text("No activity found for this filter.", style: TextStyle(color: AppColors.textSecondary))),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _activityLogs.length,
                          itemBuilder: (context, index) {
                            final log = _activityLogs[index];
                            final type = log['activity_type'] ?? 'unknown';
                            final action = log['activity_action'] ?? '';
                            final refName = log['reference_name'] ?? '';
                            final date = _formatDate(log['created_at']);
                            
                            String desc = "$action $refName".trim();
                            if (desc.isEmpty) desc = action;
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              elevation: 0,
                              color: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getColorForType(type).withValues(alpha: 0.1),
                                  child: Icon(_getIconForType(type), color: _getColorForType(type), size: 18),
                                ),
                                title: Text(type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                                subtitle: Text(desc, style: const TextStyle(color: AppColors.textPrimary)),
                                trailing: Text(date, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              ),
                            );
                          },
                        ),
                        
                      const SizedBox(height: 24),
                      
                      // Subject Performance Overview
                      if (_selectedFilter == 'all' || _selectedFilter == 'exam') ...[
                        const Text("Subject Overview", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                        const SizedBox(height: 12),
                        if (_subjectPerformance != null && _subjectPerformance!['has_exams'] == true) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.trending_up, color: Colors.green, size: 16),
                                          SizedBox(width: 8),
                                          Text("Strong Subjects", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if ((_subjectPerformance!['strong'] as List).isEmpty)
                                        const Text("None yet", style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
                                      else
                                        ...(_subjectPerformance!['strong'] as List).map((s) => Text("• $s", style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.trending_down, color: Colors.red, size: 16),
                                          SizedBox(width: 8),
                                          Text("Weak Subjects", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if ((_subjectPerformance!['weak'] as List).isEmpty)
                                        const Text("None yet", style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
                                      else
                                        ...(_subjectPerformance!['weak'] as List).map((s) => Text("• $s", style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          const Card(
                            elevation: 0,
                            color: AppColors.surface,
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text("No exams written yet", style: TextStyle(color: AppColors.textSecondary)),
                            ),
                          )
                        ],
                        const SizedBox(height: 24),
                      ],
                      
                      // Exam Stats (if showing all or exams)
                      if ((_selectedFilter == 'all' || _selectedFilter == 'exam') && _examAttempts.isNotEmpty) ...[
                        const Text("Exam Performance", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                        const SizedBox(height: 12),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _examAttempts.length,
                          itemBuilder: (context, index) {
                            final exam = _examAttempts[index];
                            return Card(
                               margin: const EdgeInsets.only(bottom: 8),
                               elevation: 0,
                               color: AppColors.surface,
                               shape: RoundedRectangleBorder(
                                 borderRadius: BorderRadius.circular(12),
                                 side: const BorderSide(color: AppColors.border),
                               ),
                               child: ListTile(
                                 title: Text("${exam['category']} - ${exam['subject']}", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                 subtitle: Text("Score: ${exam['score']} / ${exam['total_questions']} | Date: ${_formatDate(exam['attempt_date'])}", style: const TextStyle(color: AppColors.textSecondary)),
                               )
                            );
                          },
                        )
                      ]
                    ],
                  ),
                ),
    );
  }
  
  Widget _buildStatColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
      ],
    );
  }
}
