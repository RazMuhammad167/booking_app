import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:booking_app/features/auth/data/providers/auth_repository_provider.dart';
import 'package:booking_app/features/auth/domain/entities/app_user.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_booking.dart';
import 'package:booking_app/features/appointments/domain/entities/appointment_slot.dart';
import 'package:booking_app/features/appointments/presentation/controllers/booking_controller.dart';
import 'package:booking_app/features/appointments/presentation/slot_providers.dart';
import 'package:booking_app/shared/widgets/info_state_view.dart';

/// The central hub for clients to browse and book available slots,
/// and review their previously scheduled appointments.
class AppointmentDashboard extends ConsumerWidget {
  const AppointmentDashboard({required this.user, super.key});

  final AppUser user;

  static const _sectionTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsState = ref.watch(availableSlotsProvider);
    final bookingState = ref.watch(bookingControllerProvider);
    final bookingsState = ref.watch(userBookingsProvider(user.id));
    final theme = Theme.of(context);

    ref.listen<BookingOperationState>(
      bookingControllerProvider,
      (previous, next) {
        if (next.message != null && next.message != previous?.message) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(next.message!),
                backgroundColor: next.isSuccess
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
                margin: const EdgeInsets.all(16),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
        }
      },
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user.name}',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'Book your next session',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.logout_rounded, color: theme.colorScheme.error, size: 20),
              tooltip: 'Sign out',
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(availableSlotsProvider);
          ref.invalidate(userBookingsProvider(user.id));
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 120, 20, 40),
          children: [
            _SectionHeader(title: 'Available Slots', count: slotsState.asData?.value.length),
            const SizedBox(height: 16),
            slotsState.when(
              data: (slots) {
                if (slots.isEmpty) {
                  return const InfoStateView(
                    message: 'No slots available right now.',
                    icon: Icons.event_busy_rounded,
                  );
                }
                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: slots.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    return _SlotCard(
                      slot: slot,
                      isLoading: bookingState.isLoading,
                      onBook: () => ref
                          .read(bookingControllerProvider.notifier)
                          .book(
                            slot: slot,
                            userId: user.id,
                            userName: user.name,
                          ),
                    );
                  },
                );
              },
              loading: () => const _LoadingShimmer(),
              error: (err, stackTrace) => InfoStateView(
                message: 'Error loading slots',
                icon: Icons.error_outline_rounded,
                onRetry: () => ref.invalidate(availableSlotsProvider),
              ),
            ),
            
            const SizedBox(height: 40),
            _SectionHeader(title: 'Your Appointments', count: bookingsState.asData?.value.length),
            const SizedBox(height: 16),
            bookingsState.when(
              data: (bookings) {
                if (bookings.isEmpty) {
                  return const InfoStateView(
                    message: 'No upcoming appointments.',
                    icon: Icons.bookmark_add_outlined,
                  );
                }
                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: bookings.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return _BookingListItem(booking: booking);
                  },
                );
              },
              loading: () => const _LoadingShimmer(),
              error: (err, stackTrace) => InfoStateView(
                message: 'Error loading appointments',
                icon: Icons.error_outline_rounded,
                onRetry: () => ref.invalidate(userBookingsProvider(user.id)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.count});
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: AppointmentDashboard._sectionTitleStyle),
        if (count != null && count! > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({required this.slot, required this.onBook, required this.isLoading});
  final AppointmentSlot slot;
  final VoidCallback onBook;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = DateFormat('EEE, MMM d').format(slot.start);
    final time = '${DateFormat('hh:mm').format(slot.start)} - ${DateFormat('hh:mm a').format(slot.end)}';
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.event_available_rounded, color: theme.primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slot.title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(day, style: theme.textTheme.bodyMedium),
                  Text(
                    time,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 40,
              child: ElevatedButton(
                onPressed: isLoading ? null : onBook,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Book'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingListItem extends StatelessWidget {
  const _BookingListItem({required this.booking});
  final AppointmentBooking booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardTheme.color?.withValues(alpha: 0.5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Colors.green, size: 20),
        ),
        title: Text(booking.slotTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          DateFormat('EEEE, MMM d at hh:mm a').format(booking.slotStart),
          style: theme.textTheme.bodySmall,
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
