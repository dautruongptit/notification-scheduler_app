import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'notification_list_screen.dart';
import 'token_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _unreadCount = 0;

  final _screens = const [
    HomeScreen(),
    NotificationListScreen(),
    TokenScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _unreadCount = NotificationService.instance.unreadCount;

    // Lắng nghe notification mới → cập nhật badge
    NotificationService.instance.onNewNotification.stream.listen((_) {
      if (mounted) {
        setState(() {
          _unreadCount = NotificationService.instance.unreadCount;
        });
      }
    });
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
      // Khi vào tab Notification → đánh dấu đã đọc
      if (index == 1) {
        NotificationService.instance.markAllRead();
        _unreadCount = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _unreadCount > 0,
              label: Text('$_unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _unreadCount > 0,
              label: Text('$_unreadCount'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Thông báo',
          ),
          const NavigationDestination(
            icon: Icon(Icons.token_outlined),
            selectedIcon: Icon(Icons.token),
            label: 'FCM Token',
          ),
        ],
      ),
    );
  }
}
