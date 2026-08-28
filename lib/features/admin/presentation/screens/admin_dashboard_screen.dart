import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'admin_users_screen.dart';
import 'admin_questions_screen.dart';
import 'admin_books_screen.dart';
import 'admin_exams_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_support_issues_screen.dart';
import '../../../../core/constants/api_config.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, int> _counts = {
    'users': 0,
    'questions': 0,
    'books': 0,
    'exams': 0,
    'categories': 0,
    'support_issues': 0,
  };
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/admin_stats.php');
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final body = response.body.trim();
        final data = jsonDecode(body);
        if (data['success'] == true && data['counts'] != null) {
          final rawCounts = data['counts'] as Map<String, dynamic>;
          final parsed = <String, int>{};
          rawCounts.forEach((k, v) {
            parsed[k] = int.tryParse(v.toString()) ?? 0;
          });
          if (mounted) {
            setState(() {
              _counts = {
                'users': parsed['users'] ?? 0,
                'questions': parsed['questions'] ?? 0,
                'books': parsed['books'] ?? 0,
                'exams': parsed['exams'] ?? 0,
                'categories': parsed['categories'] ?? 0,
                'support_issues': parsed['support_issues'] ?? 0,
              };
            });
          }
        } else {
          if (mounted) setState(() => _error = data['message']?.toString() ?? 'Failed to load stats');
        }
      } else {
        if (mounted) setState(() => _error = 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Cannot connect to server. Check XAMPP.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigate(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null || user.uid != 'admin_uid_20') {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Access Denied: Admin privileges required.',
                style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final loc = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;

    final cards = [
      {'title': 'Users', 'count': _counts['users'] ?? 0, 'icon': Icons.people_outline_rounded, 'color': AppColors.accentOrange, 'screen': const AdminUsersScreen()},
      {'title': 'Questions', 'count': _counts['questions'] ?? 0, 'icon': Icons.help_outline_rounded, 'color': AppColors.accentBlue, 'screen': const AdminQuestionsScreen()},
      {'title': 'Books', 'count': _counts['books'] ?? 0, 'icon': Icons.menu_book_rounded, 'color': AppColors.accentPurple, 'screen': const AdminBooksScreen()},
      {'title': 'Exams', 'count': _counts['exams'] ?? 0, 'icon': Icons.assignment_outlined, 'color': AppColors.accentGreen, 'screen': const AdminExamsScreen()},
      {'title': 'Categories', 'count': _counts['categories'] ?? 0, 'icon': Icons.category_outlined, 'color': AppColors.primaryLight, 'screen': const AdminCategoriesScreen()},
      {'title': 'Support', 'count': _counts['support_issues'] ?? 0, 'icon': Icons.headset_mic_outlined, 'color': AppColors.error, 'screen': const AdminSupportIssuesScreen()},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (Navigator.canPop(context))
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    loc.translate('admin_panel'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  const LanguageSelector(isCompact: true),
                  IconButton(
                    icon: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                        : const Icon(Icons.refresh, color: AppColors.textSecondary),
                    tooltip: 'Refresh Stats',
                    onPressed: _isLoading ? null : _fetchStats,
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppColors.error),
                    tooltip: 'Logout',
                    onPressed: () async {
                      await authProvider.logout();
                      if (context.mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                      }
                    },
                  ),
                ],
              ),
            ),

            // Error banner
            if (_error.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.error, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error, style: const TextStyle(color: AppColors.error, fontSize: 12))),
                    TextButton(onPressed: _fetchStats, child: const Text('Retry', style: TextStyle(color: AppColors.error, fontSize: 12))),
                  ],
                ),
              ),

            // Grid
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: size.width < 600 ? (size.width / 2) - 28 : 220,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    final color = card['color'] as Color;
                    final screen = card['screen'] as Widget;
                    return GestureDetector(
                      onTap: () => _navigate(screen),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(card['icon'] as IconData, color: color, size: 28),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${card['count']}',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              card['title'] as String,
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
