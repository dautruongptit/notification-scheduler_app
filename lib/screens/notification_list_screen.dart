import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../models/notification_model.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  @override
  void initState() {
    super.initState();
    // Rebuild khi có notification mới
    NotificationService.instance.onNewNotification.stream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = NotificationService.instance.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          if (list.isNotEmpty)
            TextButton(
              onPressed: () {
                NotificationService.instance.markAllRead();
                setState(() {});
              },
              child: const Text('Đọc tất cả',
                  style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: list.isEmpty ? _buildEmpty() : _buildList(list),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none,
              size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Chưa có thông báo nào',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
          const SizedBox(height: 8),
          Text('Scheduler sẽ gửi khi có bản ghi PENDING trong DB',
              style:
                  TextStyle(color: Colors.grey.shade400, fontSize: 12),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildList(List<AppNotification> list) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: list.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 70),
      itemBuilder: (ctx, i) => _NotifTile(
        notif: list[i],
        onTap: () {
          setState(() => list[i].isRead = true);
          _handleTap(list[i]);
        },
      ),
    );
  }

  void _handleTap(AppNotification notif) {
    switch (notif.screen) {
      case 'appointment_detail':
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => _DetailScreen(
            notif: notif,
            icon: '📅',
            color: Colors.blue,
            screenName: 'Chi tiết lịch hẹn',
          ),
        ));
        break;
      case 'transaction_detail':
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => _DetailScreen(
            notif: notif,
            icon: '💰',
            color: Colors.green,
            screenName: 'Chi tiết giao dịch',
          ),
        ));
        break;
      case 'promotion_list':
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => _DetailScreen(
            notif: notif,
            icon: '🎁',
            color: Colors.orange,
            screenName: 'Danh sách khuyến mãi',
          ),
        ));
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mở màn hình: ${notif.screen}')),
        );
    }
  }
}

// ── Notification tile ────────────────────────────────────────────────────────
class _NotifTile extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback onTap;

  const _NotifTile({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unread = !notif.isRead;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: unread
            ? const Color(0xFF1E4D8C).withOpacity(.04)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _typeColor(notif.type).withOpacity(.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(notif.typeIcon,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: _typeColor(notif.type).withOpacity(.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          notif.typeLabel,
                          style: TextStyle(
                              color: _typeColor(notif.type),
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _timeAgo(notif.receivedAt),
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 11),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1E4D8C),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.title,
                    style: TextStyle(
                      fontWeight:
                          unread ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notif.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'APPOINTMENT': return Colors.blue;
      case 'TRANSACTION': return Colors.green;
      case 'PROMOTION':   return Colors.orange;
      default:            return Colors.blueGrey;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60)  return 'vừa xong';
    if (diff.inMinutes < 60)  return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24)    return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }
}

// ── Detail screen ────────────────────────────────────────────────────────────
class _DetailScreen extends StatelessWidget {
  final AppNotification notif;
  final String icon;
  final Color color;
  final String screenName;

  const _DetailScreen({
    required this.notif,
    required this.icon,
    required this.color,
    required this.screenName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(screenName)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon + title hero
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: color.withOpacity(.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                        child: Text(icon,
                            style: const TextStyle(fontSize: 38))),
                  ),
                  const SizedBox(height: 16),
                  Text(notif.title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(notif.body,
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 14),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Data payload debug
            const Text('📦 Data Payload từ Spring Boot',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: notif.data.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontFamily: 'monospace', fontSize: 13),
                      children: [
                        TextSpan(text: '"${e.key}"',
                            style: const TextStyle(color: Color(0xFF9CDCFE))),
                        const TextSpan(text: ': ',
                            style: TextStyle(color: Colors.white70)),
                        TextSpan(text: '"${e.value}"',
                            style: const TextStyle(color: Color(0xFFCE9178))),
                      ],
                    ),
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Thời gian nhận
            Row(
              children: [
                Icon(Icons.access_time,
                    size: 16, color: Colors.grey.shade500),
                const SizedBox(width: 6),
                Text(
                  'Nhận lúc: ${notif.receivedAt.hour}:${notif.receivedAt.minute.toString().padLeft(2, '0')} '
                  '${notif.receivedAt.day}/${notif.receivedAt.month}/${notif.receivedAt.year}',
                  style: TextStyle(
                      color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
