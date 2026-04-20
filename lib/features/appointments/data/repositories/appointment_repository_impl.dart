import 'package:hive_flutter/hive_flutter.dart';
import 'package:booking_app/core/errors/app_exception.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_booking.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_slot.dart';
import 'package:booking_app/features/appointments/domain/repositories/appointment_repository.dart';

/// Implementation of the [AppointmentRepository] interface.
/// Powered by [Hive] for professional-grade local data stability.
class AppointmentRepositoryImpl implements AppointmentRepository {
  AppointmentRepositoryImpl();

  static const String _kSlotsBox = 'slots_db';
  static const String _kBookingsBox = 'bookings_db';

  Future<Box<AppointmentSlot>> get _slots => Hive.openBox<AppointmentSlot>(_kSlotsBox);
  Future<Box<AppointmentBooking>> get _bookings => Hive.openBox<AppointmentBooking>(_kBookingsBox);

  Future<void> _seedSlotsIfNeeded() async {
    final slotsBox = await _slots;
    if (slotsBox.isNotEmpty) return;
    
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day + 1, 9); 
    
    final List<AppointmentSlot> initialSlots = [];
    
    // Seed Doctor Slots
    for (int i = 0; i < 5; i++) {
      initialSlots.add(AppointmentSlot(
        id: 'doc_slot_$i',
        title: 'Doctor Consultation ${i + 1}',
        start: base.add(Duration(hours: i)),
        end: base.add(Duration(hours: i, minutes: 45)),
        categoryId: 'doctor',
      ));
    }
    
    // Seed Consultant Slots
    for (int i = 0; i < 5; i++) {
      initialSlots.add(AppointmentSlot(
        id: 'cons_slot_$i',
        title: 'Business Advisory ${i + 1}',
        start: base.add(Duration(hours: i + 5)),
        end: base.add(Duration(hours: i + 5, minutes: 45)),
        categoryId: 'consultant',
      ));
    }

    for (final slot in initialSlots) {
      await slotsBox.put(slot.id, slot);
    }
  }

  @override
  Future<List<AppointmentSlot>> fetchAvailableSlots() async {
    await _seedSlotsIfNeeded();
    final slotsBox = await _slots;
    final bookingsBox = await _bookings;
    
    final bookedSlotIds = bookingsBox.values.map((b) => b.slotId).toSet();
    
    return slotsBox.values
        .where((slot) => !bookedSlotIds.contains(slot.id))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Future<List<AppointmentBooking>> fetchBookingsForUser(String userId) async {
    final bookingsBox = await _bookings;
    return bookingsBox.values.where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
  }

  @override
  Future<List<AppointmentBooking>> fetchAllBookings() async {
    final bookingsBox = await _bookings;
    return bookingsBox.values.toList()
      ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
  }

  @override
  Future<void> bookSlot({
    required AppointmentSlot slot,
    required String userId,
    required String userName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final bookingsBox = await _bookings;
    if (bookingsBox.values.any((b) => b.slotId == slot.id)) {
      throw AppException('This slot was already booked.');
    }

    final newBooking = AppointmentBooking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      slotId: slot.id,
      slotTitle: slot.title,
      slotStart: slot.start,
      userId: userId,
      userName: userName,
      bookedAt: DateTime.now(),
    );

    await bookingsBox.put(newBooking.id, newBooking);
    
    // Mark slot as booked locally in Hive if we were storing state there, 
    // but we currently derive availability from bookings box.
  }
}

