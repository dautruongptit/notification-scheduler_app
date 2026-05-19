# 📱 Flutter Notification Demo
## Tích hợp Push Notification — Spring Boot Scheduler → FCM → Flutter

---

## 📁 Cấu trúc Project

```
lib/
├── main.dart                          # Entry point, khởi tạo Firebase
├── models/
│   └── notification_model.dart        # Model AppNotification
├── services/
│   └── notification_service.dart      # Singleton xử lý toàn bộ FCM
├── api/
│   └── device_token_api.dart          # Gửi FCM token lên Spring Boot
└── screens/
    ├── main_screen.dart               # Bottom navigation + badge
    ├── home_screen.dart               # Trang chủ + banner foreground
    ├── notification_list_screen.dart  # Danh sách thông báo + detail
    └── token_screen.dart              # Xem FCM token + test tools
```

---

## 🚀 HƯỚNG DẪN CÀI ĐẶT TỪNG BƯỚC

### BƯỚC 1 — Tạo Firebase Project

1. Vào https://console.firebase.google.com
2. **Add project** → đặt tên → tắt Google Analytics (không cần cho demo)
3. **Add Android app**:
   - Package name: `com.example.notification_demo`
   - App nickname: `Notification Demo`
4. **Tải file** `google-services.json`
5. **Đặt file** vào: `android/app/google-services.json`

> ⚠️ Không commit file này lên Git!

---

### BƯỚC 2 — Cài FlutterFire CLI và generate config

```bash
# Cài FlutterFire CLI
dart pub global activate flutterfire_cli

# Đăng nhập Firebase
firebase login

# Generate firebase_options.dart tự động
flutterfire configure --project=TEN_PROJECT_FIREBASE
```

Lệnh này tự tạo file `lib/firebase_options.dart` với config cho từng platform.

---

### BƯỚC 3 — Cập nhật android/build.gradle

```gradle
// android/build.gradle (project level)
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.1'
    }
}
```

```gradle
// android/app/build.gradle (app level)
plugins {
    id 'com.android.application'
    id 'com.google.gms.google-services'   // Thêm dòng này
    id 'kotlin-android'
    id 'dev.flutter.flutter-gradle-plugin'
}

android {
    compileSdk 34
    defaultConfig {
        applicationId "com.example.notification_demo"
        minSdk 21          // Tối thiểu API 21 cho FCM
        targetSdk 34
    }
}
```

---

### BƯỚC 4 — Cập nhật main.dart với firebase_options

```dart
// Sửa lại phần khởi tạo Firebase trong main.dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,  // Import từ firebase_options.dart
);
```

---

### BƯỚC 5 — Cài packages

```bash
flutter pub get
```

---

### BƯỚC 6 — Cấu hình URL backend

Mở file `lib/api/device_token_api.dart` và sửa:

```dart
// Android emulator gọi localhost của máy tính
static const _baseUrl = 'http://10.0.2.2:8080';

// iOS simulator
// static const _baseUrl = 'http://localhost:8080';

// Thiết bị thật (cùng WiFi)
// static const _baseUrl = 'http://192.168.1.xxx:8080';

// Production
// static const _baseUrl = 'https://your-domain.com';
```

---

### BƯỚC 7 — Chạy app

```bash
# Kiểm tra thiết bị kết nối
flutter devices

# Chạy debug
flutter run

# Chạy release (test notification chính xác hơn)
flutter run --release
```

---

## 🧪 TEST THÔNG BÁO

### Cách 1 — Firebase Console (test nhanh)

1. Firebase Console → Messaging → **Create your first campaign**
2. Notification title: `Test thông báo`
3. Notification text: `Scheduler đã gửi thành công!`
4. Target → **Send test message**
5. Paste FCM token từ tab **"FCM Token"** trong app → Add → Test

### Cách 2 — Thêm Custom Data (test điều hướng)

Trong "Additional options" → Custom data:
```
screen  : appointment_detail
type    : APPOINTMENT
notifId : 999
```

### Cách 3 — Từ Spring Boot backend (end-to-end test)

```sql
-- Đảm bảo customer_id 1001 đã có FCM token trong bảng device_tokens
INSERT INTO notifications (
    id, customer_id, notif_type, title, message,
    status, notify_at, retry_count, created_at
) VALUES (
    seq_notifications.NEXTVAL, 1001, 'APPOINTMENT',
    'Nhắc lịch hẹn', 'Bạn có lịch hẹn lúc 14:00 hôm nay',
    'PENDING', SYSTIMESTAMP, 0, SYSTIMESTAMP
);
COMMIT;
-- Scheduler sẽ quét trong vòng 30 giây tiếp theo
```

---

## 🔍 LUỒNG XỬ LÝ TRONG APP

```
App khởi động
    │
    ├─► Firebase.initializeApp()
    ├─► NotificationService.init()
    │       ├─► requestPermission()
    │       ├─► setupLocalNotifications()
    │       ├─► getToken() → POST /api/device-tokens
    │       ├─► onTokenRefresh.listen()
    │       ├─► onMessage.listen()           ← FOREGROUND
    │       ├─► onMessageOpenedApp.listen()  ← BACKGROUND tap
    │       └─► getInitialMessage()          ← TERMINATED tap
    │
    └─► runApp(MyApp)
              │
              └─► MainScreen (BottomNav)
                      ├─► HomeScreen       (badge + banner)
                      ├─► NotificationList (danh sách + detail)
                      └─► TokenScreen      (debug + test tools)
```

---

## ⚠️ LƯU Ý QUAN TRỌNG

| Vấn đề | Giải pháp |
|--------|-----------|
| Foreground không hiện notification | Dùng `flutter_local_notifications` (đã tích hợp) |
| iOS cần thiết bị thật | Simulator không nhận FCM push |
| Android API < 33 | Không cần xin quyền POST_NOTIFICATIONS |
| Token thay đổi | `onTokenRefresh` tự gửi lên backend |
| Backend chưa chạy | App không crash, chỉ log lỗi |
| Nhiều thiết bị cùng account | Gửi đến tất cả thiết bị `is_active = 1` |

---

## 📦 Packages sử dụng

| Package | Version | Mục đích |
|---------|---------|----------|
| firebase_core | ^3.1.0 | Firebase khởi tạo |
| firebase_messaging | ^15.0.0 | Nhận FCM push |
| flutter_local_notifications | ^17.0.0 | Hiện notification foreground |
| dio | ^5.4.0 | HTTP gọi backend |
| shared_preferences | ^2.2.0 | Lưu FCM token local |
