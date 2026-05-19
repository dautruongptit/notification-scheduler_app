import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../models/notification_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppNotification? _latestNotif;

  @override
  void initState() {
    super.initState();
    // Lắng nghe notification mới → hiển thị banner
    NotificationService.instance.onNewNotification.stream.listen((notif) {
      if (mounted) {
        setState(() => _latestNotif = notif);
        // Tự ẩn banner sau 4 giây
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted) setState(() => _latestNotif = null);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Demo'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(
              'assets/images/spring_logo.png',
              width: 28,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.developer_mode, color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Banner khi nhận notification foreground ──────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _latestNotif != null
                ? _NotifBanner(
                    notif: _latestNotif!,
                    onDismiss: () => setState(() => _latestNotif = null),
                  )
                : const SizedBox.shrink(),
          ),

          // ── Nội dung trang chủ ───────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(),
                  const SizedBox(height: 20),
                  _buildFlowCard(),
                  const SizedBox(height: 20),
                  _buildQuickStats(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E4D8C), Color(0xFF2E75B6)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications_active, color: Colors.white, size: 28),
              SizedBox(width: 10),
              Text(
                'Push Notification System',
                style: TextStyle(color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Spring Boot Scheduler → Firebase FCM → Flutter',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _statusChip(Icons.check_circle, 'FCM Ready', Colors.greenAccent),
              const SizedBox(width: 8),
              _statusChip(Icons.schedule, 'Scan 30s', Colors.orangeAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildFlowCard() {
    const steps = [
      ('🗄', 'DB', 'status=PENDING'),
      ('⚙️', 'Scheduler', 'mỗi 30 giây'),
      ('🌐', 'Firebase', 'FCM API'),
      ('📱', 'Flutter', 'Bạn nhận được!'),
    ];
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Luồng hoạt động',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: steps.map((s) {
                final isLast = s == steps.last;
                return Row(
                  children: [
                    Column(children: [
                      Text(s.$1, style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 4),
                      Text(s.$2,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 11)),
                      Text(s.$3,
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 10)),
                    ]),
                    if (!isLast)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: Icon(Icons.arrow_forward_ios,
                            size: 12, color: Colors.grey),
                      ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final total  = NotificationService.instance.notifications.length;
    final unread = NotificationService.instance.unreadCount;
    return Row(
      children: [
        Expanded(child: _statCard('Tổng thông báo', '$total', Icons.inbox, Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _statCard('Chưa đọc', '$unread', Icons.mark_email_unread, Colors.orange)),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: color.withOpacity(.2))),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

// ── Banner hiển thị khi nhận notification foreground ────────────────────────
class _NotifBanner extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback onDismiss;

  const _NotifBanner({required this.notif, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E4D8C),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.15), blurRadius: 8)
        ],
      ),
      child: Row(
        children: [
          Text(notif.typeIcon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notif.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
                Text(notif.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 18),
            onPressed: onDismiss,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
