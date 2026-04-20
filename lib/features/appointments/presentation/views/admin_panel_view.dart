import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:booking_app/features/auth/domain/entities/app_user.dart';
import 'package:booking_app/features/auth/presentation/providers.dart';
import 'package:booking_app/features/appointments/presentation/slot_providers.dart';

class AdminPanelView extends ConsumerWidget {
  final AppUser user;
  const AdminPanelView({required this.user, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E3A8A),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Professional Panel',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'Group: ${user.groupId ?? 'Generic'}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(text: 'BOOKINGS', icon: Icon(Icons.calendar_view_day_rounded)),
              Tab(text: 'CLIENTS', icon: Icon(Icons.group_rounded)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingsTab(groupId: user.groupId ?? ''),
            _ClientsTab(groupId: user.groupId ?? ''),
          ],
        ),
      ),
    );
  }
}

class _BookingsTab extends ConsumerWidget {
  final String groupId;
  const _BookingsTab({required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsState = ref.watch(groupBookingsProvider(groupId));

    return bookingsState.when(
      data: (bookings) {
        if (bookings.isEmpty) {
          return const Center(child: Text('No bookings in your group yet.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_pin_rounded, color: Color(0xFF2563EB)),
                ),
                title: Text(
                  booking.userName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.slotTitle),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEE, MMM d • hh:mm a').format(booking.slotStart),
                      style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _ClientsTab extends ConsumerWidget {
  final String groupId;
  const _ClientsTab({required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsState = ref.watch(groupUsersProvider(groupId));

    return clientsState.when(
      data: (clients) {
        if (clients.isEmpty) {
          return const Center(child: Text('No clients registered in your panel.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: clients.length,
          itemBuilder: (context, index) {
            final client = clients[index];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF1E3A8A).withValues(alpha: 0.1),
                  child: const Icon(Icons.person_rounded, color: Color(0xFF1E3A8A)),
                ),
                title: Text(
                  client.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(client.email),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Client', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}
