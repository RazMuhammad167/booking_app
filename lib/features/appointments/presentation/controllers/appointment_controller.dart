import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/appointment_booking.dart';
import '../slot_providers.dart';
import '../../../auth/presentation/providers.dart';

class AppointmentState {
  final List<AppointmentBooking> userBookings;
  final bool isLoading;

  AppointmentState({this.userBookings = const [], this.isLoading = false});

  AppointmentState copyWith({
    List<AppointmentBooking>? userBookings,
    bool? isLoading,
  }) {
    return AppointmentState(
      userBookings: userBookings ?? this.userBookings,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AppointmentController
    extends StateNotifier<AsyncValue<AppointmentState>> {
  final Ref _ref;

  AppointmentController(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    final user = _ref.watch(authProvider).value;
    if (user != null) {
      _ref.listen(userBookingsProvider(user.id), (previous, next) {
        next.when(
          data: (bookings) {
            state = AsyncValue.data(AppointmentState(userBookings: bookings));
          },
          loading: () => state = const AsyncValue.loading(),
          error: (e, st) => state = AsyncValue.error(e, st),
        );
      });
    }
  }
}

final appointmentControllerProvider =
    StateNotifierProvider<AppointmentController, AsyncValue<AppointmentState>>((
      ref,
    ) {
      return AppointmentController(ref);
    });
