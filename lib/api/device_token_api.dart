import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class DeviceTokenApi {
  // TODO: Thay bằng URL backend thực tế
  static const _baseUrl = 'http://10.0.2.2:8080'; // Android emulator → localhost
  // static const _baseUrl = 'http://localhost:8080'; // iOS simulator

  static final _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        // TODO: Thêm Authorization header nếu backend yêu cầu JWT
        // 'Authorization': 'Bearer $token',
      },
    ),
  );

  /// Gửi FCM token lên backend để lưu vào bảng device_tokens
  static Future<bool> register(String fcmToken) async {
    try {
      final response = await _dio.post(
        '/api/device-tokens',
        data: {
          'fcmToken': fcmToken,
          'platform': Platform.isAndroid ? 'ANDROID' : 'IOS',
          'deviceName': Platform.isAndroid ? 'Android Device' : 'iOS Device',
        },
      );
      debugPrint('[API] Token registered: ${response.statusCode}');
      return response.statusCode == 200;
    } on DioException catch (e) {
      debugPrint('[API] Register failed: ${e.message}');
      // Không crash app nếu backend chưa chạy
      return false;
    } catch (e) {
      debugPrint('[API] Unexpected error: $e');
      return false;
    }
  }
}
