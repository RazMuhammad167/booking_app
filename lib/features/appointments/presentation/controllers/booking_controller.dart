import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/core/errors/app_exception.dart';
import 'package:booking_app/core/services/notification_service.dart';
import 'package:booking_app/features/appointments/data/providers/appointment_repository_provider.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_slot.dart';
import 'package:booking_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:booking_app/features/appointments/presentation/slot_providers.dart';

/// Represents the state of a booking operation triggered by the user.
/// Contains [isLoading] to prevent duplicate submissions and [message] for UI alerts.
class BookingOperationState {
  final bool isLoading;
  final String? message;
  final bool isSuccess;

  const BookingOperationState({
    this.isLoading = false,
    this.message,
    this.isSuccess = false,
  });

  BookingOperationState copyWith({
    bool? isLoading,
    String? message,
    bool? isSuccess,
  }) {
    return BookingOperationState(
      isLoading: isLoading ?? this.isLoading,
      message: message,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

/// A state notifier controller managing the UI interaction logic for booking a slot.
class BookingController extends Notifier<BookingOperationState> {
  BookingController();

  @override
  BookingOperationState build() => const BookingOperationState();


  late final AppointmentRepository _repository;

  Future<void> book({
    required AppointmentSlot slot,
    required String userId,
    required String userName,
  }) async {
    _repository = ref.read(appointmentRepositoryProvider);
    state = const BookingOperationState(isLoading: true);
    try {
      await _repository.bookSlot(
        slot: slot,
        userId: userId,
        userName: userName,
      );

      await NotificationService.instance.showBookingNotification(slot);

      ref.invalidate(availableSlotsProvider);
      ref.invalidate(userBookingsProvider(userId));

      state = const BookingOperationState(
        isSuccess: true,
        message: 'Appointment confirmed',
      );
    } on AppException catch (e) {
      state = BookingOperationState(
        message: e.message,
        isSuccess: false,
      );
    } catch (_) {
      state = const BookingOperationState(
        message: 'Unable to reserve slot right now.',
        isSuccess: false,
      );
    }
  }
}

final bookingControllerProvider =
    NotifierProvider<BookingController, BookingOperationState>(
  BookingController.new,
);
