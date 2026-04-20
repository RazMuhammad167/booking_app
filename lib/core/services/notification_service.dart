import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_slot.dart';

/// Wraps the Flutter local notifications API so we can reuse it from anywhere.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidNotify = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(
      android: androidNotify,
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: settings);
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    await _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }


  Future<void> showBookingNotification(AppointmentSlot slot) async {
    final schedule = DateFormat('MMM d, hh:mm a').format(slot.start);
    const androidDetails = AndroidNotificationDetails(
      'booking_confirmation',
      'Booking confirmations',
      channelDescription: 'Notifies the user when a slot is booked',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();

    await _plugin.show(
      id: slot.id.hashCode,
      title: 'Booking confirmed',
      body: '${slot.title} - $schedule',
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
    );
  }
}
