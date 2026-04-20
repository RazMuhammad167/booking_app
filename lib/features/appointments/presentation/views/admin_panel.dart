import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:booking_app/features/auth/domain/entities/app_user.dart';
import 'package:booking_app/features/auth/data/providers/auth_repository_provider.dart';
import 'package:booking_app/features/auth/presentation/providers.dart';
import 'package:booking_app/features/appointments/presentation/slot_providers.dart';
import 'package:booking_app/shared/widgets/info_state_view.dart';

/// The main dashboard for administrative tasks.
/// Admins can oversee all user bookings and assign admin privileges to other users.
class AdminHome extends ConsumerWidget {
  const AdminHome({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Admin Control'),
          elevation: 0,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.logout_rounded, color: theme.colorScheme.error, size: 20),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
              ),
            )
          ],
          bottom: TabBar(
            indicatorColor: theme.primaryColor,
            indicatorWeight: 3,
            labelColor: theme.primaryColor,
            unselectedLabelColor: theme.textTheme.bodyMedium?.color,
            tabs: const [
              Tab(text: 'Bookings', icon: Icon(Icons.list_alt_rounded)),
              Tab(text: 'User Management', icon: Icon(Icons.people_alt_rounded)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _BookingsTab(),
            _UsersTab(),
          ],
        ),
      ),
    );
  }
}

class _BookingsTab extends ConsumerWidget {
  const _BookingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsState = ref.watch(allBookingsProvider);
    final theme = Theme.of(context);
    
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(allBookingsProvider);
      },
      child: bookingsState.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return const InfoStateView(
              message: 'No active bookings.',
              icon: Icons.calendar_today_rounded,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                        child: Icon(Icons.person_rounded, color: theme.primaryColor),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.slotTitle,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Client: ${booking.userName}',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              DateFormat('EEE, MMM d • hh:mm a').format(booking.slotStart),
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.primaryColor),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Icon(Icons.access_time_rounded, size: 14, color: theme.textTheme.bodySmall?.color),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('hh:mm').format(booking.bookedAt),
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => InfoStateView(
          message: 'Error loading bookings.',
          icon: Icons.error_outline_rounded,
          onRetry: () => ref.invalidate(allBookingsProvider),
        ),
      ),
    );
  }
}

class _UsersTab extends ConsumerWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersState = ref.watch(allUsersProvider);
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(allUsersProvider);
      },
      child: usersState.when(
        data: (users) {
          if (users.isEmpty) {
            return const InfoStateView(
              message: 'Account list is empty.',
              icon: Icons.people_outline_rounded,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final appUser = users[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: appUser.isAdmin ? Colors.red.withValues(alpha: 0.1) : theme.primaryColor.withValues(alpha: 0.1),
                    child: Icon(
                      appUser.isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_outline_rounded,
                      color: appUser.isAdmin ? Colors.red : theme.primaryColor,
                    ),
                  ),
                  title: Text(
                    appUser.name,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(appUser.email, style: theme.textTheme.bodySmall),
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (value) async {
                      if (value == 'toggle') {
                        final newRole = appUser.isAdmin ? UserRole.client : UserRole.admin;
                        try {
                          await ref.read(authRepositoryProvider).updateUserRole(appUser.id, newRole);
                          ref.invalidate(allUsersProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Updated ${appUser.name} to ${appUser.isAdmin ? 'Client' : 'Admin'}'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Failed to update role')),
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(appUser.isAdmin ? 'Demote to User' : 'Promote to Admin'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => InfoStateView(
          message: 'Error loading user list.',
          icon: Icons.error_outline_rounded,
          onRetry: () => ref.invalidate(allUsersProvider),
        ),
      ),
    );
  }
}
