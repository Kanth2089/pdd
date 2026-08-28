import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';

class AdminSupportIssuesScreen extends StatefulWidget {
  const AdminSupportIssuesScreen({super.key});

  @override
  State<AdminSupportIssuesScreen> createState() => _AdminSupportIssuesScreenState();
}

class _AdminSupportIssuesScreenState extends State<AdminSupportIssuesScreen> {
  List<dynamic> _issues = [];
  bool _isLoading = false;
  String _error = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fetchIssues();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _fetchIssues(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchIssues({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) setState(() { _isLoading = true; _error = ''; });
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/support.php');
      debugPrint('[AdminSupport] GET $uri');
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      debugPrint('[AdminSupport] STATUS ${response.statusCode}');
      debugPrint('[AdminSupport] BODY ${response.body.substring(0, response.body.length.clamp(0, 300))}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'success') {
          if (mounted) setState(() => _issues = data['issues'] ?? []);
        } else {
          if (mounted && !silent) setState(() => _error = data['message']?.toString() ?? 'Failed to load issues');
        }
      } else {
        if (mounted && !silent) setState(() => _error = 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[AdminSupport] ERROR $e');
      if (mounted && !silent) setState(() => _error = e.toString());
    } finally {
      if (mounted && !silent) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(int id, String action) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/support.php');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': action, 'id': id}),
      ).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        _fetchIssues();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Issue marked as $action!'), backgroundColor: AppColors.success),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'solved': return AppColors.success;
      case 'rejected': return AppColors.error;
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Support Issues (${_issues.length})', style: const TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: _fetchIssues,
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
                      const SizedBox(height: 12),
                      Text('Unable to load support issues:\n$_error',
                          style: const TextStyle(color: AppColors.error), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _fetchIssues,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _issues.isEmpty
                  ? const Center(child: Text('No support issues found.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)))
                  : RefreshIndicator(
                      onRefresh: _fetchIssues,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _issues.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final issue = _issues[index];
                          final id = int.tryParse(issue['id'].toString()) ?? 0;
                          final username = issue['username']?.toString() ?? 'Student';
                          final email = issue['email']?.toString() ?? '';
                          final message = issue['message']?.toString() ?? '';
                          final status = issue['status']?.toString() ?? 'Pending';
                          final date = issue['created_at']?.toString() ?? '';
                          final sc = _statusColor(status);

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: sc.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(username,
                                          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: sc.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(status.toUpperCase(),
                                          style: TextStyle(color: sc, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                if (email.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(email, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                ],
                                if (date.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(date, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                ],
                                const SizedBox(height: 8),
                                Text(message, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                                if (status.toLowerCase() == 'pending') ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => _updateStatus(id, 'solved'),
                                        icon: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 18),
                                        label: const Text('Solve', style: TextStyle(color: AppColors.success)),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        onPressed: () => _updateStatus(id, 'rejected'),
                                        icon: const Icon(Icons.cancel_outlined, color: AppColors.error, size: 18),
                                        label: const Text('Reject', style: TextStyle(color: AppColors.error)),
                                      ),
                                    ],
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
