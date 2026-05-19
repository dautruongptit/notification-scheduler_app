class AppNotification {
  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime receivedAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.receivedAt,
    this.isRead = false,
  });

  String get type    => data['type']    ?? 'ALERT';
  String get screen  => data['screen']  ?? 'home';
  String get notifId => data['notifId'] ?? '';

  String get typeLabel {
    switch (type) {
      case 'APPOINTMENT':  return 'Lịch hẹn';
      case 'TRANSACTION':  return 'Giao dịch';
      case 'PROMOTION':    return 'Khuyến mãi';
      default:             return 'Thông báo';
    }
  }

  String get typeIcon {
    switch (type) {
      case 'APPOINTMENT':  return '📅';
      case 'TRANSACTION':  return '💰';
      case 'PROMOTION':    return '🎁';
      default:             return '🔔';
    }
  }
}
