import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/reusable_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              context.read<NotificationProvider>().clearAll();
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, _) {
          if (notificationProvider.isLoading) {
            return const LoadingWidget();
          }

          if (notificationProvider.notifications.isEmpty) {
            return Center(
              child: EmptyStateWidget(
                icon: Icons.notifications_off,
                title: 'No Notifications',
                message: 'You\'re all caught up!',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: notificationProvider.notifications.length,
            itemBuilder: (context, index) {
              final notification =
                  notificationProvider.notifications[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: _NotificationCard(
                  notification: notification,
                  onMarkAsRead: () {
                    notificationProvider
                        .markAsRead(notification.id);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onMarkAsRead;

  const _NotificationCard({
    required this.notification,
    required this.onMarkAsRead,
  });

  IconData _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.workout:
        return Icons.fitness_center;
      case NotificationType.achievement:
        return Icons.star;
      case NotificationType.reminder:
        return Icons.schedule;
      case NotificationType.message:
        return Icons.message;
    }
  }

  Color _getColor(BuildContext context, NotificationType type) {
    switch (type) {
      case NotificationType.workout:
        return Theme.of(context).primaryColor;
      case NotificationType.achievement:
        return Colors.amber;
      case NotificationType.reminder:
        return Colors.blue;
      case NotificationType.message:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: notification.read ? null : onMarkAsRead,
      padding: const EdgeInsets.all(AppSpacing.lg),
      backgroundColor: notification.read
          ? Theme.of(context).colorScheme.surface
          : Theme.of(context).primaryColor.withOpacity(0.1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: _getColor(context, notification.type),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              _getIcon(notification.type),
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notification.body,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _formatTime(notification.timestamp),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          if (!notification.read)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}