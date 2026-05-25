import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      _NotifItem(
        icon: Icons.check_circle_rounded,
        color: AppTheme.successColor,
        title: 'Appointment Confirmed',
        subtitle: 'Your appointment with Dr. Sarah Johnson has been confirmed.',
        time: '2 hours ago',
      ),
      _NotifItem(
        icon: Icons.schedule_rounded,
        color: AppTheme.warningColor,
        title: 'Upcoming Appointment',
        subtitle: 'Reminder: You have an appointment tomorrow at 10:00 AM.',
        time: '5 hours ago',
      ),
      _NotifItem(
        icon: Icons.medical_information_rounded,
        color: AppTheme.primaryColor,
        title: 'New Medical Record',
        subtitle: 'Dr. Michael Chen has added a new medical record.',
        time: '1 day ago',
      ),
      _NotifItem(
        icon: Icons.campaign_rounded,
        color: AppTheme.accentColor,
        title: 'Health Tip',
        subtitle: 'Stay hydrated! Drink at least 8 glasses of water daily.',
        time: '2 days ago',
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        title: const Text('Notifications'),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              'Mark all read',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius:
                  BorderRadius.circular(AppTheme.borderRadiusLarge),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: notif.color.withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(AppTheme.borderRadiusMedium),
                  ),
                  child: Icon(notif.icon, color: notif.color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notif.title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notif.subtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notif.time,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotifItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  _NotifItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}
