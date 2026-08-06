import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../timetable/presentation/screens/timetable_screen.dart';
import '../../../timetable/presentation/providers/timetable_provider.dart';
import '../../../timetable/domain/timetable_model.dart';
import '../../../books/presentation/screens/books_screen.dart';
import '../../../exams/presentation/screens/exams_list_screen.dart';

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
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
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
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final langProvider = Provider.of<LanguageProvider>(context);

    // Format today's date as dd-MM-yyyy
    final today = DateTime.now();
    final formattedDate = "${today.day.toString().padLeft(2, '0')}-${today.month.toString().padLeft(2, '0')}-${today.year}";

    return Scaffold(
      backgroundColor: const Color(0xff0f172a), // Dark blue background matching web
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Topbar Header (matching Web dashboard header style)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                color: const Color(0xff1e293b), // Dark Slate Topbar
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 600;
                    final userInfo = Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person, color: Colors.purple[800]),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Welcome ${user?.name ?? 'User'}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );

                    final actions = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Language Dropdown Selector
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: DropdownButton<String>(
                            value: langProvider.currentLanguageCode == 'te' ? 'Telugu' : 'English',
                            underline: const SizedBox(),
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                            style: const TextStyle(color: Colors.black, fontSize: 14),
                            onChanged: (val) {
                              if (val == 'Telugu') {
                                langProvider.changeLanguage('te');
                              } else {
                                langProvider.changeLanguage('en');
                              }
                            },
                            items: const [
                              DropdownMenuItem(value: 'English', child: Text('English')),
                              DropdownMenuItem(value: 'Telugu', child: Text('Telugu')),
                            ],
                          ),
                        ),
                        const SizedBox(width: 15),
                        // Red Logout Button
                        ElevatedButton(
                          onPressed: () {
                            authProvider.logout();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffdc2626), // Red color
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          child: const Text(
                            "Logout",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    );

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          userInfo,
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: actions,
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: userInfo),
                          actions,
                        ],
                      );
                    }
                  },
                ),
              ),

              const SizedBox(height: 50),

              // Title Section "Study Timetable" & Date
              Center(
                child: Column(
                  children: [
                    const Text(
                      "Study Timetable",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xff1e293b),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_month, color: Colors.blue, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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

              const SizedBox(height: 30),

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
                        iconColor: Colors.blueAccent,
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
                        iconColor: Colors.amberAccent,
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
                        iconColor: Colors.tealAccent,
                        onOpen: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ExamsListScreen()),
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
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onOpen,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        color: const Color(0xff1e293b).withOpacity(0.55),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 36),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff4f46e5), Color(0xff6366f1)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xff4f46e5).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: onOpen,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Open",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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
      final format = DateFormat('hh:mm a');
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
      final format = DateFormat('hh:mm a');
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
    final format = DateFormat('hh:mm a');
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff4338ca), Color(0xff6d28d9)], // indigo to violet
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff4f46e5).withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.hourglass_top, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      statusLabel,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Text(
                displayTask.time,
                style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            displayTask.subject,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            "Topic: ${displayTask.topic}",
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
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
