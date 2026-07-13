import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // 🟢 THÊM PACKAGE HTTP ĐỂ KẾT NỐI SERVER

class ApiClient {
  // Class cấu trúc chờ sẵn để nâng cấp kết nối API server Cloud sau này.
  // Hiện tại hệ thống đang ưu tiên chạy SQLite Offline để tối ưu tốc độ phản hồi
  // và tiết kiệm tài nguyên băng thông cục bộ cho người dùng.

  final String baseUrl = "https://api.kamicraft-origami.com/v1";

  /// Hàm kết nối Internet lấy danh sách đề xuất xếp giấy mới từ server Cloud
  Future<List<dynamic>> fetchRemoteOrigamiModels() async {
    try {
      debugPrint("Connecting to $baseUrl/models...");

      final url = Uri.parse('$baseUrl/models');
      // Thiết lập gọi API với thời gian chờ tối đa 10 giây (Timeout)
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // Giải mã JSON UTF-8 an toàn tránh lỗi tiếng Việt
        final List<dynamic> remoteData = jsonDecode(utf8.decode(response.bodyBytes));
        debugPrint("Successfully fetched ${remoteData.length} models from cloud.");
        return remoteData;
      } else {
        debugPrint("Server returned error code: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      // Bắt các lỗi mất mạng, không có kết nối Internet (SocketException) hoặc quá thời gian chờ
      debugPrint("Cloud Network connection pipeline error: $e");
      return [];
    }
  }
}