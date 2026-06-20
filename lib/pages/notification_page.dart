import 'package:flutter/material.dart';

class NotificationItem {
  final String title;
  final String description;
  final String time;
  final bool isUnread;
  final IconData icon;

  const NotificationItem({
    required this.title,
    required this.description,
    required this.time,
    required this.isUnread,
    required this.icon,
  });
}

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<NotificationItem> notifications = const [
      NotificationItem(
        title: "NASA publish new article",
        description: "NASA has released new satellite imagery showing Earth's changes over the decade.",
        time: "10m ago",
        isUnread: true,
        icon: Icons.rocket_launch,
      ),
      NotificationItem(
        title: "SpaceX mission success",
        description: "The Falcon Heavy rocket has successfully deployed its latest payload into orbit.",
        time: "2h ago",
        isUnread: true,
        icon: Icons.done_all,
      ),
      NotificationItem(
        title: "Mars exploration update",
        description: "Perseverance Rover discovered interesting chemical markers in Jezero Crater.",
        time: "1d ago",
        isUnread: false,
        icon: Icons.explore,
      ),
      NotificationItem(
        title: "ISS new activity",
        description: "Astronauts completed a successful 6-hour spacewalk to upgrade solar arrays.",
        time: "3d ago",
        isUnread: false,
        icon: Icons.public,
      ),
      NotificationItem(
        title: "Astronomy weekly report",
        description: "Check out this week's guide on observing Jupiter and Saturn in the night sky.",
        time: "1w ago",
        isUnread: false,
        icon: Icons.calendar_month,
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Notification",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        itemBuilder: (context, index) {
          final item = notifications[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border(
                left: BorderSide(
                  color: item.isUnread ? const Color(0xFF059669) : Colors.transparent,
                  width: 4,
                ),
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFECFDF5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  color: const Color(0xFF059669),
                  size: 24,
                ),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: item.isUnread ? FontWeight.bold : FontWeight.w600,
                        color: const Color(0xFF0F172A),
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Text(
                    item.time,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  item.description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              trailing: item.isUnread
                  ? Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF059669),
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
