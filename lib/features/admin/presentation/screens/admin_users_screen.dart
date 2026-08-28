import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';
import 'admin_user_activity_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<dynamic> _users = [];
  bool _isLoading = false;
  String _error = '';
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  String _searchQuery = '';
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers({int page = 1}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/admin_get_users.php').replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '20',
          'search': _searchQuery,
        },
      );
      debugPrint('[AdminUsers] GET $uri');
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      debugPrint('[AdminUsers] STATUS ${response.statusCode}');
      debugPrint('[AdminUsers] BODY ${response.body.substring(0, response.body.length.clamp(0, 300))}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          final List<dynamic> fetchedUsers = data['data'] ?? [];
          if (mounted) {
            setState(() {
              _users = fetchedUsers;
              _currentPage = int.tryParse(data['page'].toString()) ?? 1;
              _totalPages = int.tryParse(data['total_pages'].toString()) ?? 1;
              _totalItems = int.tryParse(data['total'].toString()) ?? 0;
            });
          }
        } else {
          if (mounted) setState(() => _error = data['message']?.toString() ?? 'Failed to load users');
        }
      } else {
        if (mounted) setState(() => _error = 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[AdminUsers] ERROR $e');
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = query;
      _fetchUsers(page: 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Users ($_totalItems)', style: const TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: () => _fetchUsers(page: _currentPage),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search username or email...',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),

          // Body
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _error.isNotEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                              const SizedBox(height: 12),
                              Text('Unable to load users:\n$_error',
                                  style: const TextStyle(color: AppColors.error),
                                  textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _fetchUsers(page: _currentPage),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _users.isEmpty
                        ? const Center(
                            child: Text('No users found.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                          )
                        : ListView.separated(
                            itemCount: _users.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                            itemBuilder: (context, index) {
                              final u = _users[index];
                              final username = u['username']?.toString() ?? 'Unknown';
                              final email = u['email']?.toString() ?? 'No email';
                              final initials = username.isNotEmpty ? username[0].toUpperCase() : 'U';
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                                    child: Text(initials, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  ),
                                  title: Text(username,
                                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                                  subtitle: Text(email,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                  trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
                                  onTap: () {
                                    final idStr = u['id']?.toString() ?? '0';
                                    final userId = int.tryParse(idStr) ?? 0;
                                    if (userId > 0) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AdminUserActivityScreen(
                                            userId: userId,
                                            userName: username,
                                            userEmail: email,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                );
                            },
                          ),
          ),

          // Pagination
          if (_totalPages > 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _currentPage > 1 ? () => _fetchUsers(page: _currentPage - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Prev'),
                  ),
                  Text('Page $_currentPage of $_totalPages',
                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  TextButton.icon(
                    onPressed: _currentPage < _totalPages ? () => _fetchUsers(page: _currentPage + 1) : null,
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Next'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
