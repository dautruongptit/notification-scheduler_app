import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/notification_service.dart';

class TokenScreen extends StatefulWidget {
  const TokenScreen({super.key});

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen> {
  String _token = 'Đang lấy token...';
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final t = await NotificationService.instance.getToken();
    if (mounted) setState(() => _token = t ?? 'Không lấy được token');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FCM Token'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _token = 'Đang lấy token...');
              _loadToken();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Token card ──────────────────────────────────────────────────
            _buildSectionTitle('📱 FCM Token của thiết bị này'),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    _token,
                    style: const TextStyle(
                      color: Color(0xFFCE9178),
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _copied ? Colors.green : const Color(0xFF2E75B6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                        ),
                        icon: Icon(
                          _copied ? Icons.check : Icons.copy,
                          size: 16,
                        ),
                        label: Text(
                          _copied ? 'Đã copy!' : 'Copy token',
                          style: const TextStyle(fontSize: 13),
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _token));
                          setState(() => _copied = true);
                          Future.delayed(const Duration(seconds: 2), () {
                            if (mounted) setState(() => _copied = false);
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Hướng dẫn dùng token ────────────────────────────────────────
            _buildSectionTitle('🧪 Cách test thông báo'),
            const SizedBox(height: 10),

            _buildStep('1', 'Copy token ở trên',
                'Token này định danh thiết bị của bạn với Firebase.'),
            _buildStep('2', 'Vào Firebase Console',
                'Messaging → Send your first message → Test on device'),
            _buildStep('3', 'Dán token vào "Add an FCM registration token"',
                'Nhập tiêu đề, nội dung → Send test message'),
            _buildStep('4', 'Hoặc gửi từ backend Spring Boot',
                'INSERT vào bảng notifications với notify_at = SYSDATE'),
            _buildStep('5', 'Xem kết quả',
                'Tab "Thông báo" sẽ cập nhật realtime khi nhận được.'),

            const SizedBox(height: 24),

            // ── SQL mẫu ─────────────────────────────────────────────────────
            _buildSectionTitle('🗄 SQL test nhanh từ Oracle'),
            const SizedBox(height: 10),
            _buildSqlBlock(),

            const SizedBox(height: 24),

            // ── FCM data payload ────────────────────────────────────────────
            _buildSectionTitle('📦 Data payload mẫu (Custom data Firebase Console)'),
            const SizedBox(height: 10),
            _buildPayloadTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) => Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      );

  Widget _buildStep(String num, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFF1E4D8C),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(num,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                Text(desc,
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSqlBlock() {
    const sql = '''INSERT INTO notifications (
  id, customer_id, notif_type,
  title, message, status,
  notify_at, retry_count, created_at
) VALUES (
  seq_notifications.NEXTVAL,
  1001,                    -- customer_id của bạn
  'APPOINTMENT',
  'Nhắc lịch hẹn',
  'Bạn có lịch hẹn lúc 14:00 hôm nay',
  'PENDING',
  SYSTIMESTAMP,            -- gửi ngay lập tức
  0,
  SYSTIMESTAMP
);
COMMIT;''';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            sql,
            style: const TextStyle(
              color: Color(0xFFD4D4D4),
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: sql));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã copy SQL!')),
              );
            },
            icon: const Icon(Icons.copy, size: 14),
            label: const Text('Copy SQL', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF9CDCFE),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayloadTable() {
    final rows = [
      ['screen', 'appointment_detail', 'Mở màn hình lịch hẹn'],
      ['type',   'APPOINTMENT',        'Loại thông báo'],
      ['notifId','123',                'ID bản ghi trong DB'],
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1E4D8C),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: const Row(
              children: [
                Expanded(flex: 2, child: Text('Key',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(flex: 3, child: Text('Value mẫu',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(flex: 4, child: Text('Mô tả',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 12))),
              ],
            ),
          ),
          ...rows.asMap().entries.map((e) {
            final row = e.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: e.key % 2 == 0
                    ? Colors.white
                    : const Color(0xFFF8F9FA),
              ),
              child: Row(
                children: [
                  Expanded(flex: 2,
                      child: Text(row[0],
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              color: Color(0xFF9CDCFE),
                              fontSize: 12))),
                  Expanded(flex: 3,
                      child: Text(row[1],
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              color: Color(0xFFCE9178),
                              fontSize: 12))),
                  Expanded(flex: 4,
                      child: Text(row[2],
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
