import 'package:flutter/foundation.dart';
import '../../features/books/domain/book_model.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/books/presentation/providers/books_provider.dart';
import '../../features/books/presentation/screens/book_pdf_viewer_screen.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  // Global navigator key to show in-app dialogs
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<void> init() async {
    if (kIsWeb) return;
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        // Handle background notification tap
      },
    );
  }

  Future<void> scheduleStudyNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? subject,
  }) async {
    if (kIsWeb) return;
    final tz.TZDateTime scheduledTzDate = tz.TZDateTime.from(scheduledTime, tz.local);

    // 1. Schedule Native Notification
    try {
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledTzDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'study_time_channel',
            'Study Time Notifications',
            channelDescription: 'Reminders for your study timetable',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint("Failed to schedule native notification (permissions missing?): $e");
    }

    // 2. Also Schedule In-App Popup (triggers if app is open)
    final delay = scheduledTime.difference(DateTime.now());
    if (delay.isNegative) return;

    Future.delayed(delay, () {
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.notifications_active, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(child: Text(title)),
              ],
            ),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  if (subject != null && subject.isNotEmpty) {
                    final booksProvider = Provider.of<BooksProvider>(context, listen: false);
                    if (booksProvider.allBooks.isEmpty) {
                      await booksProvider.fetchBooks();
                    }
                    
                    // Look for a book whose subject matches the notification subject
                    final matchedBook = booksProvider.allBooks
                        .cast<BookModel?>()
                        .firstWhere(
                          (b) => b != null && b.subject.trim().toLowerCase() == subject.trim().toLowerCase(),
                          orElse: () => null,
                        );
                    
                    if (matchedBook != null) {
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BookPdfViewerScreen(book: matchedBook),
                          ),
                        );
                      }
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("No book registered for subject: $subject"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  }
                },
                child: const Text("Start Studying!"),
              ),
            ],
          ),
        );
      }
    });
  }
}
