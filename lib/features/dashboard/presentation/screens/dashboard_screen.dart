import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../timetable/presentation/screens/timetable_screen.dart';
import '../../../timetable/presentation/providers/timetable_provider.dart';
import '../../../timetable/domain/timetable_model.dart';
import '../../../books/presentation/screens/books_screen.dart';
import '../../../exams/presentation/screens/exams_list_screen.dart';
import 'ai_chatbot_screen.dart' as full_chatbot;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _DashboardContent(),
    const BooksScreen(),
    const ExamsListScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _screens[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const full_chatbot.AiChatbotScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 30),
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.navBg.withValues(alpha: 0.8),
          border: Border(top: BorderSide(color: AppColors.glassBorder)),
        ),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              backgroundColor: Colors.transparent,
              elevation: 0,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu_book_outlined),
                  activeIcon: Icon(Icons.menu_book),
                  label: 'Books',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.quiz_outlined),
                  activeIcon: Icon(Icons.quiz),
                  label: 'Quiz',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final today = DateTime.now();
    final formattedDate = "${today.day.toString().padLeft(2, '0')}-${today.month.toString().padLeft(2, '0')}-${today.year}";

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
          ),
          Positioned(
            top: 200,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Bar / Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                            border: Border.all(color: AppColors.bg1, width: 2),
                            boxShadow: const [
                              BoxShadow(color: AppColors.primary, spreadRadius: 1.5),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome back,",
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                              Text(
                                user?.name ?? 'Student',
                                style: Theme.of(context).textTheme.titleLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Title Section "Study Timetable" & Date
                  Center(
                    child: Column(
                      children: [
                        Text(
                          "Dashboard",
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surface2,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today_rounded, color: AppColors.primaryLight, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  if (user != null)
                    _ActiveTaskWidget(userId: user.uid),

                  const SizedBox(height: 20),

                  // Responsive Cards Section (Timetable, Books, Exams)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final useRow = constraints.maxWidth > 800;
                        final cards = [
                          _buildMenuCard(
                            context,
                            title: "Timetable",
                            icon: Icons.calendar_month_rounded,
                            iconColor: AppColors.blue,
                            iconBgColor: AppColors.blueBg,
                            onOpen: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const TimetableScreen()),
                              );
                            },
                          ),
                          _buildMenuCard(
                            context,
                            title: "Books",
                            icon: Icons.menu_book_rounded,
                            iconColor: AppColors.amber,
                            iconBgColor: AppColors.amberBg,
                            onOpen: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const BooksScreen()),
                              );
                            },
                          ),
                          _buildMenuCard(
                            context,
                            title: "Exams",
                            icon: Icons.quiz_rounded,
                            iconColor: AppColors.green,
                            iconBgColor: AppColors.greenBg,
                            onOpen: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const ExamsListScreen()),
                              );
                            },
                          ),
                          _buildMenuCard(
                            context,
                            title: "AI Chatbot",
                            icon: Icons.smart_toy_rounded,
                            iconColor: AppColors.purple,
                            iconBgColor: AppColors.purpleBg,
                            onOpen: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const full_chatbot.AiChatbotScreen(),
                                ),
                              );
                            },
                          ),
                        ];

                        if (useRow) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.all(10), child: c))).toList(),
                          );
                        } else {
                          return Column(
                            children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 20), child: c)).toList(),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required VoidCallback onOpen,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onOpen,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  child: const Text(
                    "Open",
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveTaskWidget extends StatefulWidget {
  final String userId;
  const _ActiveTaskWidget({required this.userId});

  @override
  State<_ActiveTaskWidget> createState() => _ActiveTaskWidgetState();
}

class _ActiveTaskWidgetState extends State<_ActiveTaskWidget> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TimetableProvider>(context, listen: false).loadActiveTimetable(widget.userId);
    });
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool _isTaskActiveOrUpcoming(TimetableDay day, DateTime now) {
    try {
      final parts = day.time.split(' - ');
      if (parts.length != 2) return false;
      final format = DateFormat('h:mm a');
      final endTimeOfDay = TimeOfDay.fromDateTime(format.parse(parts[1]));
      final endDateTime = DateTime(now.year, now.month, now.day, endTimeOfDay.hour, endTimeOfDay.minute);
      return now.isBefore(endDateTime);
    } catch (_) {
      return false;
    }
  }

  Duration _getRemainingTime(TimetableDay day, DateTime now) {
    try {
      final parts = day.time.split(' - ');
      final format = DateFormat('h:mm a');
      final endTimeOfDay = TimeOfDay.fromDateTime(format.parse(parts[1]));
      var endDateTime = DateTime(now.year, now.month, now.day, endTimeOfDay.hour, endTimeOfDay.minute);
      if (endDateTime.isBefore(now)) {
        endDateTime = endDateTime.add(const Duration(days: 1));
      }
      return endDateTime.difference(now);
    } catch (_) {
      return Duration.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timetableProvider = Provider.of<TimetableProvider>(context);
    final dateStr = DateFormat('yyyy-MM-dd').format(_now);
    final todayTasks = timetableProvider.activeTimetable?.days.where((d) => d.date == dateStr).toList() ?? [];
    
    TimetableDay? displayTask;
    for (var task in todayTasks) {
      if (_isTaskActiveOrUpcoming(task, _now)) {
        displayTask = task;
        break;
      }
    }

    if (displayTask == null) {
      return const SizedBox.shrink();
    }

    final parts = displayTask.time.split(' - ');
    final format = DateFormat('h:mm a');
    final startTimeOfDay = TimeOfDay.fromDateTime(format.parse(parts[0]));
    final startDateTime = DateTime(_now.year, _now.month, _now.day, startTimeOfDay.hour, startTimeOfDay.minute);
    
    final isUpcoming = _now.isBefore(startDateTime);
    
    String statusLabel;
    String timeLabel;
    
    if (isUpcoming) {
      statusLabel = "UPCOMING SESSION";
      final diff = startDateTime.difference(_now);
      if (diff.inHours > 0) {
        timeLabel = "Starts in ${diff.inHours}h ${diff.inMinutes.remainder(60)}m";
      } else {
        timeLabel = "Starts in ${diff.inMinutes} mins";
      }
    } else {
      statusLabel = "ACTIVE SESSION";
      final remaining = _getRemainingTime(displayTask, _now);
      final minsLeft = remaining.inMinutes;
      timeLabel = minsLeft > 0 ? "$minsLeft minutes left" : "Ending now...";
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.cardBg.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.hourglass_top, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Text(
                displayTask.time,
                style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            displayTask.subject,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            "Topic: ${displayTask.topic}",
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: AppColors.cardBg.withValues(alpha: 0.15),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Status:",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Text(
                timeLabel,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
