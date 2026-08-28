import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/timetable_model.dart';
import '../providers/timetable_provider.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  DateTime _selectedDate = DateTime.now();
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        Provider.of<TimetableProvider>(
          context,
          listen: false,
        ).loadActiveTimetable(authProvider.currentUser!.uid);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<DateTime> _generateDateStrip() {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);
    List<DateTime> dates = [];
    for (int i = 0; i < lastDay.day; i++) {
      dates.add(firstDay.add(Duration(days: i)));
    }
    return dates;
  }

  @override
  Widget build(BuildContext context) {
    final timetableProvider = Provider.of<TimetableProvider>(context);
    final dates = _generateDateStrip();
    
    // Removing unused hasData variable
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          "Timetable",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Calendar Strip
            Container(
              color: AppColors.navBg.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(_selectedDate),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Icon(Icons.calendar_today, color: AppColors.textSecondary, size: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 70,
                    child: ListView.builder(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: dates.length,
                      itemBuilder: (context, index) {
                        final date = dates[index];
                        final isSelected = date.day == _selectedDate.day && date.month == _selectedDate.month;
                        
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDate = date;
                            });
                          },
                          child: Container(
                            width: 50,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(date).substring(0, 3), // Mon, Tue
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isSelected ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.white : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      date.day.toString(),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? AppColors.textPrimary : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Timeline List
            Expanded(
              child: Builder(
                builder: (context) {
                  final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
                  final daysForDate = timetableProvider.activeTimetable?.days.where((d) => d.date == dateStr).toList() ?? [];
                  
                  if (daysForDate.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        if (authProvider.currentUser != null) {
                          await Provider.of<TimetableProvider>(context, listen: false)
                              .loadActiveTimetable(authProvider.currentUser!.uid);
                        }
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.event_busy, size: 64, color: AppColors.border),
                                  const SizedBox(height: 16),
                                  const Text("No tasks scheduled for this day.", style: TextStyle(color: AppColors.textSecondary)),
                                  const SizedBox(height: 8),
                                  TextButton.icon(
                                    onPressed: () => _showAddScheduleModal(context, _selectedDate),
                                    icon: const Icon(Icons.add),
                                    label: const Text("Schedule a Task", style: TextStyle(color: AppColors.primary)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      if (authProvider.currentUser != null) {
                        await Provider.of<TimetableProvider>(context, listen: false)
                            .loadActiveTimetable(authProvider.currentUser!.uid);
                      }
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      itemCount: daysForDate.length,
                      itemBuilder: (context, index) {
                        final item = daysForDate[index];
                        // Cycle through some nice colors
                        final colors = [AppColors.accentOrange, Colors.purple, AppColors.accentGreen, AppColors.accentBlue];
                        final color = colors[index % colors.length];
                        
                        return _buildTimelineItem(
                          time: item.time,
                          subject: item.subject,
                          topic: item.topic,
                          color: color,
                          icon: Icons.menu_book_outlined,
                          isCompleted: item.status == 'Completed' || item.isCompleted,
                          isCurrent: index == 0 && !item.isCompleted, // simple mock for current task
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddScheduleModal(context, _selectedDate),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddScheduleModal(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    final isPast = date.isBefore(DateTime(now.year, now.month, now.day));

    if (isPast) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cannot schedule for past dates")));
      return;
    }

    List<int> availableHours = [];
    if (isToday) {
      for (int i = now.hour; i < 24; i++) {
        availableHours.add(i);
      }
    } else {
      for (int i = 0; i < 24; i++) {
        availableHours.add(i);
      }
    }

    if (availableHours.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No hours left today. Please select tomorrow.")));
      return;
    }

    List<int> availableMinutes = List.generate(60, (index) => index);

    final subjectController = TextEditingController();
    final topicController = TextEditingController();
    int selectedDuration = 60; // default 60 mins
    
    int selectedHour = availableHours.first;
    int selectedMinute = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Schedule Preparation", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: subjectController,
                    decoration: InputDecoration(
                      labelText: "Subject (e.g., Mathematics)", 
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: topicController,
                    decoration: InputDecoration(
                      labelText: "Topic (e.g., Algebra)", 
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  const Text("When are you free to start?", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: availableHours.contains(selectedHour) ? selectedHour : availableHours.first,
                              onChanged: (int? newValue) {
                                if (newValue != null) {
                                  setModalState(() => selectedHour = newValue);
                                }
                              },
                              items: availableHours.map<DropdownMenuItem<int>>((int value) {
                                final ampm = value >= 12 ? 'PM' : 'AM';
                                final displayHour = value == 0 ? 12 : (value > 12 ? value - 12 : value);
                                return DropdownMenuItem<int>(
                                  value: value,
                                  child: Text("$displayHour $ampm", style: const TextStyle(fontSize: 16)),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: selectedMinute,
                              onChanged: (int? newValue) {
                                if (newValue != null) {
                                  setModalState(() => selectedMinute = newValue);
                                }
                              },
                              items: availableMinutes.map<DropdownMenuItem<int>>((int value) {
                                return DropdownMenuItem<int>(
                                  value: value,
                                  child: Text(value.toString().padLeft(2, '0'), style: const TextStyle(fontSize: 16)),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text("Duration", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [30, 60, 90, 120].map((dur) {
                      final isSelected = selectedDuration == dur;
                      return ChoiceChip(
                        label: Text("$dur mins"),
                        selected: isSelected,
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        onSelected: (val) {
                          if (val) setModalState(() => selectedDuration = dur);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (subjectController.text.trim().isEmpty || topicController.text.trim().isEmpty) return;
                        
                        // Validate again because time might have passed while modal was open
                        final currentNow = DateTime.now();
                        final isStillToday = date.year == currentNow.year && date.month == currentNow.month && date.day == currentNow.day;
                        
                        if (isStillToday) {
                          if (selectedHour < currentNow.hour) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Selected hour has passed. Please select an upcoming hour.")));
                             return;
                          }
                        }

                        _scheduleTask(date, subjectController.text.trim(), topicController.text.trim(), selectedDuration, TimeOfDay(hour: selectedHour, minute: selectedMinute));
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Schedule Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _scheduleTask(DateTime date, String subject, String topic, int durationMins, TimeOfDay selectedTime) {
    final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
    
    DateTime startTime = DateTime(date.year, date.month, date.day, selectedTime.hour, selectedTime.minute);
    
    final endTime = startTime.add(Duration(minutes: durationMins));
    final timeString = "${DateFormat('hh:mm a').format(startTime)} - ${DateFormat('hh:mm a').format(endTime)}";
    final dateString = DateFormat('yyyy-MM-dd').format(date);

    final newDay = TimetableDay(
      date: dateString,
      time: timeString,
      subject: subject,
      topic: topic,
      durationMinutes: durationMins,
      status: 'Pending',
    );
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.uid ?? 'guest';

    timetableProvider.addTimetableEntry(newDay, userId: userId);
    
    NotificationService().scheduleStudyNotification(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: "Time to Prepare: $subject",
      body: "Topic: $topic. You scheduled $durationMins mins of preparation.",
      scheduledTime: startTime,
      subject: subject,
    );
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Task Scheduled"),
          content: Text("Scheduled successfully!\nYou will be notified at: ${DateFormat('hh:mm a').format(startTime)}"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTimelineItem({
    required String time,
    required String subject,
    required String topic,
    required Color color,
    required IconData icon,
    required bool isCompleted,
    required bool isCurrent,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline line & dot
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColors.success : (isCurrent ? AppColors.primary : AppColors.border),
                    shape: BoxShape.circle,
                    border: isCurrent ? Border.all(color: AppColors.primaryLight, width: 3) : null,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.border,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Content Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isCurrent ? color.withValues(alpha: 0.1) : AppColors.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isCurrent ? color.withValues(alpha: 0.3) : AppColors.border,
                ),
                boxShadow: isCurrent ? [] : [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12,
                          color: isCurrent ? color : AppColors.textSecondary,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (isCompleted)
                        const Icon(Icons.check_circle, color: AppColors.success, size: 16)
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isCurrent ? AppColors.surface : color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, color: color, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              topic,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
