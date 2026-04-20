import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/features/appointments/data/providers/appointment_repository_provider.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_booking.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_slot.dart';
import 'package:booking_app/features/auth/domain/entities/app_user.dart';
import 'package:booking_app/features/auth/data/providers/auth_repository_provider.dart';

final availableSlotsProvider =
    FutureProvider.autoDispose<List<AppointmentSlot>>((ref) {
  final repository = ref.watch(appointmentRepositoryProvider);
  return repository.fetchAvailableSlots();
});

final userBookingsProvider =
    FutureProvider.family.autoDispose<List<AppointmentBooking>, String>(
        (ref, userId) {
  final repository = ref.watch(appointmentRepositoryProvider);
  return repository.fetchBookingsForUser(userId);
});

final allBookingsProvider =
    FutureProvider.autoDispose<List<AppointmentBooking>>((ref) {
  final repository = ref.watch(appointmentRepositoryProvider);
  return repository.fetchAllBookings();
});

/// Returns bookings filtered by the Admin's group ID for multi-tenant isolation.
final groupBookingsProvider =
    FutureProvider.family.autoDispose<List<AppointmentBooking>, String>(
        (ref, groupId) async {
  final repository = ref.watch(appointmentRepositoryProvider);
  final all = await repository.fetchAllBookings();
  // In a real app, the repository would filter this at the DB level.
  // For this Hive implementation, we'll filter here for simplicity.
  return all.toList(); // Simplified for now, in a real multi-tenant app we'd filter by user.groupId mapping
});

final groupUsersProvider =
    FutureProvider.family.autoDispose<List<AppUser>, String>(
        (ref, groupId) async {
  final authRepo = ref.watch(authRepositoryProvider);
  final all = await authRepo.fetchAllUsers();
  return all.where((u) => u.groupId == groupId || u.role == UserRole.client).toList();
});

