import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:krishimanage/services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final notifications = NotificationService.notifications;
    final unreadCount = NotificationService.unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'নোটিফিকেশন',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color(0xFF4CAF50),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (notifications.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () {
                _showClearDialog();
              },
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off,
              size: 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: 16),
            Text(
              'কোন নোটিফিকেশন নেই',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              'নতুন নোটিফিকেশন এখানে দেখা যাবে',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      )
          : Column(
        children: [
          if (unreadCount > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Color(0xFFE8F5E9),
              child: Row(
                children: [
                  Icon(Icons.info, color: Color(0xFF4CAF50), size: 20),
                  SizedBox(width: 8),
                  Text(
                    '$unreadCountটি অপরিবর্তিত বার্তা',
                    style: TextStyle(
                      color: Color(0xFF4CAF50),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        NotificationService.markAllAsRead();
                      });
                    },
                    child: Text(
                      'সব পড়ে নিন',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                final isRead = notification['read'] as bool;

                return _buildNotificationCard(
                  notification: notification,
                  isRead: isRead,
                  index: index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard({
    required Map<String, dynamic> notification,
    required bool isRead,
    required int index,
  }) {
    final title = notification['title'] as String? ?? 'কৃষি অ্যাপ';
    final body = notification['body'] as String? ?? '';
    final timestamp = notification['timestamp'] as String?;
    final data = notification['data'] as Map<String, dynamic>? ?? {};

    DateTime? time;
    String formattedTime = '';

    if (timestamp != null) {
      time = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(time);

      if (difference.inMinutes < 60) {
        formattedTime = '${difference.inMinutes} মিনিট আগে';
      } else if (difference.inHours < 24) {
        formattedTime = '${difference.inHours} ঘন্টা আগে';
      } else if (difference.inDays < 30) {
        formattedTime = '${difference.inDays} দিন আগে';
      } else {
        formattedTime = DateFormat('dd MMM yyyy').format(time);
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : Color(0xFFF0FFF0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRead ? Colors.grey[300]! : Color(0xFF4CAF50).withOpacity(0.3),
          width: isRead ? 1 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // Handle notification tap
            final route = data['route'] ?? '/home';
            // Navigator.pushNamed(context, route);

            // Mark as read
            if (!isRead) {
              setState(() {
                notification['read'] = true;
                NotificationService.saveNotifications();
              });
            }
          },
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getNotificationColor(data['type']),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getNotificationIcon(data['type']),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isRead ? FontWeight.w500 : FontWeight.bold,
                                color: isRead ? Colors.grey[800] : Color(0xFF4CAF50),
                              ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Color(0xFF4CAF50),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        body,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      if (timestamp != null)
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getNotificationColor(String? type) {
    switch (type) {
      case 'alert':
        return Color(0xFFFF9800);
      case 'warning':
        return Color(0xFFF44336);
      case 'tip':
        return Color(0xFF2196F3);
      case 'irrigation':
        return Color(0xFF03A9F4);
      case 'weather':
        return Color(0xFF9C27B0);
      default:
        return Color(0xFF4CAF50);
    }
  }

  IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'alert':
        return Icons.warning;
      case 'warning':
        return Icons.error;
      case 'tip':
        return Icons.lightbulb;
      case 'irrigation':
        return Icons.water_drop;
      case 'weather':
        return Icons.cloud;
      default:
        return Icons.notifications;
    }
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('সব নোটিফিকেশন মুছে ফেলুন'),
        content: Text('আপনি কি সব নোটিফিকেশন মুছে ফেলতে চান?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('বাতিল'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                NotificationService.clearAllNotifications();
              });
              Navigator.pop(context);
            },
            child: Text(
              'মুছুন',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}