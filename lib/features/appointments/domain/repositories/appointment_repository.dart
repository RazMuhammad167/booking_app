import '../entities/appointment_booking.dart';
import '../entities/appointment_slot.dart';

abstract class AppointmentRepository {
  Future<List<AppointmentSlot>> fetchAvailableSlots();
  Future<List<AppointmentBooking>> fetchBookingsForUser(String userId);
  Future<List<AppointmentBooking>> fetchAllBookings();
  Future<void> bookSlot({
    required AppointmentSlot slot,
    required String userId,
    required String userName,
  });
}
