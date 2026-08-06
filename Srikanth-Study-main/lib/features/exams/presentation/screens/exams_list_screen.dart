import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/exams_provider.dart';
import 'cbt_exam_screen.dart';

class ExamsListScreen extends StatelessWidget {
  const ExamsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final examCategories = [
      {
        'name': 'Police',
        'icon': Icons.security_rounded,
        'desc': 'SI & Constable Mock Tests',
      },
      {
        'name': 'Banking',
        'icon': Icons.account_balance_rounded,
        'desc': 'IBPS, SBI PO & Clerk Prep',
      },
      {
        'name': 'Railway',
        'icon': Icons.train_rounded,
        'desc': 'RRB NTPC & Group D Exams',
      },
      {
        'name': 'SSC',
        'icon': Icons.assignment_ind_rounded,
        'desc': 'SSC CGL, CHSL Mock Papers',
      },
      {
        'name': 'Groups',
        'icon': Icons.group_work_rounded,
        'desc': 'State PSC Group 1 & 2',
      },
      {
        'name': 'TSPSC',
        'icon': Icons.location_city_rounded,
        'desc': 'Telangana State Exams',
      },
      {
        'name': 'APPSC',
        'icon': Icons.landscape_rounded,
        'desc': 'Andhra Pradesh State Exams',
      },
      {
        'name': 'UPSC',
        'icon': Icons.gavel_rounded,
        'desc': 'Civil Services Prelims CBT',
      },
    ];

    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.currentUser?.uid ?? 'guest_user';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          "Exams",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          itemCount: examCategories.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final cat = examCategories[index];

            return InkWell(
              onTap: () {
                final name = cat['name'] as String;
                Provider.of<ExamsProvider>(
                  context,
                  listen: false,
                ).startExam(name, userId);

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CbtExamScreen(categoryName: name),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        cat['icon'] as IconData,
                        size: 28,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat['name'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat['desc'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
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
