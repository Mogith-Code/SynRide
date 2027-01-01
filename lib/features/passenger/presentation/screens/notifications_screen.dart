import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final int _currentBottomNavIndex = 3; // 3 = Alerts active tab
  bool _markAllRead = false;

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'title': 'Bus 177 arriving in 3 minutes',
      'subtitle': 'Your tracked bus is approaching Main Station.',
      'time': '2 min ago',
      'icon': Icons.directions_bus_rounded,
      'iconBg': AppColors.primaryTint,
      'iconColor': AppColors.primary,
      'isUnread': true,
      'cardBg': AppColors.primaryTint,
      'borderColor': AppColors.primaryTint,
    },
    {
      'id': '2',
      'title': 'Bus 342 delayed by 7 minutes',
      'subtitle': 'Due to heavy traffic near City Square.',
      'time': '5 min ago',
      'icon': Icons.warning_amber_rounded,
      'iconBg': AppColors.warningTint,
      'iconColor': AppColors.warningText,
      'isUnread': false,
      'cardBg': Colors.white,
      'borderColor': AppColors.track,
    },
    {
      'id': '3',
      'title': 'High congestion on MG Road',
      'subtitle': 'Consider alternate route via Ring Road.',
      'time': '12 min ago',
      'icon': Icons.error_outline_rounded,
      'iconBg': AppColors.dangerTint,
      'iconColor': AppColors.danger,
      'isUnread': false,
      'cardBg': Colors.white,
      'borderColor': AppColors.track,
    },
    {
      'id': '4',
      'title': 'Seats available on Bus 215',
      'subtitle': 'Your preferred bus now has 32 seats available.',
      'time': '18 min ago',
      'icon': Icons.check_circle_outline_rounded,
      'iconBg': AppColors.successTint,
      'iconColor': AppColors.successText,
      'isUnread': false,
      'cardBg': Colors.white,
      'borderColor': AppColors.track,
    },
    {
      'id': '5',
      'title': 'Rain expected in 2 hours',
      'subtitle': 'Plan your travel accordingly. Buses may face delays.',
      'time': '30 min ago',
      'icon': Icons.thunderstorm_outlined,
      'iconBg': AppColors.primaryTint,
      'iconColor': AppColors.teal,
      'isUnread': false,
      'cardBg': Colors.white,
      'borderColor': AppColors.track,
    },
    {
      'id': '6',
      'title': 'AI Suggestion: Leave in 5 minutes',
      'subtitle': 'Optimal departure time to catch Bus 177 with low crowd.',
      'time': '1 hr ago',
      'icon': Icons.bolt_rounded,
      'iconBg': AppColors.primaryTint,
      'iconColor': AppColors.primary,
      'isUnread': false,
      'cardBg': Colors.white,
      'borderColor': AppColors.track,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _markAllRead = true;
                for (var item in _notifications) {
                  item['isUnread'] = false;
                  item['cardBg'] = Colors.white;
                  item['borderColor'] = AppColors.track;
                }
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications marked as read.'),
                ),
              );
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          itemCount: _notifications.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = _notifications[index];
            final bool isUnread = item['isUnread'] && !_markAllRead;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isUnread ? AppColors.primaryTint : item['cardBg'],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUnread ? AppColors.primaryTint : item['borderColor'],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Icon Container Box
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item['iconBg'],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item['icon'],
                      color: item['iconColor'],
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Middle Content (Title, Subtitle, Time)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'],
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['subtitle'],
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['time'],
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right Unread Indicator Dot
                  if (isUnread) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        height: 66,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_rounded, 'Home'),
            _buildNavItem(1, Icons.search_rounded, 'Search'),
            _buildNavItem(2, Icons.map_outlined, 'Map'),
            _buildNavItem(3, Icons.notifications_none_rounded, 'Alerts'),
            _buildNavItem(4, Icons.person_outline_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentBottomNavIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacementNamed(context, '/passenger/home');
        } else if (index == 1) {
          Navigator.pushNamed(context, '/passenger/search');
        } else if (index == 2) {
          Navigator.pushNamed(context, '/passenger/map');
        } else if (index == 4) {
          Navigator.pushNamed(context, '/passenger/pass');
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTint : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
