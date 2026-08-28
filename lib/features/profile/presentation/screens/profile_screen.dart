import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../admin/presentation/screens/admin_dashboard_screen.dart';
import '../../../../features/dashboard/presentation/screens/settings_screen.dart';
import '../../../../features/dashboard/presentation/screens/notifications_screen.dart';
import 'help_support_screen.dart';
import 'my_record_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Gradient Orbs
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.15),
              ),
            ),
          ),
          // Blur Effect
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.transparent),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Custom AppBar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Navigator.canPop(context)
                          ? IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
                              onPressed: () => Navigator.pop(context),
                            )
                          : const SizedBox(width: 48),
                      Text(
                        "Profile",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary),
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      children: [
                        // Avatar
                        Center(
                          child: Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 54,
                                  backgroundColor: AppColors.surface,
                                  child: Text(
                                    user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'S',
                                    style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.surface, width: 4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          user?.name ?? 'Akhil Kumar',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'akhil@gmail.com',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 32),
            
                        // Stats removed
                        const SizedBox(height: 32),
            
                        // Settings List Container
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              if (user?.uid == 'admin_uid_20') ...[
                                _buildSettingsItem(
                                  context: context,
                                  icon: Icons.admin_panel_settings_outlined,
                                  title: "Admin Panel",
                                  iconColor: AppColors.accentOrange,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                                    );
                                  },
                                ),
                                _buildDivider(),
                              ],
                              _buildSettingsItem(
                                context: context,
                                icon: Icons.assignment_ind_outlined,
                                title: "My Record",
                                iconColor: AppColors.primaryLight,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const MyRecordScreen()),
                                  );
                                },
                              ),
                              _buildDivider(),
                              _buildSettingsItem(
                                context: context,
                                icon: Icons.person_outline,
                                title: "Account Settings",
                                iconColor: AppColors.accentBlue,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                                  );
                                },
                              ),
                              _buildDivider(),
                              _buildSettingsItem(
                                context: context,
                                icon: Icons.notifications_none_outlined,
                                title: "Notifications",
                                iconColor: AppColors.accentPurple,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                                  );
                                },
                              ),
                              _buildDivider(),
                              _buildSettingsItem(
                                context: context,
                                icon: Icons.language_outlined,
                                title: "Language",
                                iconColor: AppColors.accentGreen,
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: AppColors.surface,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AppColors.glassBorder)),
                                      title: const Text("Select Language", style: TextStyle(color: AppColors.textPrimary)),
                                      content: const Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text("Please select your preferred language below:", style: TextStyle(color: AppColors.textSecondary)),
                                          SizedBox(height: 16),
                                          LanguageSelector(isCompact: false),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text("OK", style: TextStyle(color: AppColors.primaryLight)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              _buildDivider(),
                              _buildSettingsItem(
                                context: context,
                                icon: Icons.headset_mic_outlined,
                                title: "Help & Support",
                                iconColor: AppColors.textSecondary,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Logout Button
                        _buildSettingsItem(
                          context: context,
                          icon: Icons.logout,
                          title: "Logout",
                          iconColor: AppColors.error,
                          isLogout: true,
                          standalone: true,
                          onTap: () async {
                            await authProvider.logout();
                            if (context.mounted) {
                              Navigator.of(context).pushReplacementNamed('/login');
                            }
                          },
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 64),
      child: Divider(height: 1, color: AppColors.glassBorder),
    );
  }

  Widget _buildSettingsItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconColor,
    required VoidCallback onTap,
    bool isLogout = false,
    bool standalone = false,
  }) {
    Widget tile = ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isLogout ? AppColors.error.withValues(alpha: 0.15) : iconColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isLogout ? AppColors.error : iconColor, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? AppColors.error : AppColors.textPrimary,
          fontSize: 16,
          fontWeight: isLogout ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      trailing: isLogout
          ? null
          : const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
    );

    if (standalone) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.glassBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: tile,
      );
    }
    return tile;
  }
}
