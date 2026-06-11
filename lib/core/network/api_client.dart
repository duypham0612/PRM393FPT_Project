import 'dart:convert';

class ApiClient {
  // Class cấu trúc chờ sẵn để nâng cấp kết nối API server Cloud sau này.
  // Hiện tại hệ thống đang ưu tiên chạy SQLite Offline để tối ưu tốc độ phản hồi
  // và tiết kiệm tài nguyên băng thông cục bộ cho người dùng.

  final String baseUrl = "https://api.kamicraft-origami.com/v1";

  Future<void> fetchRemoteOrigamiModels() async {
    // Logic kết nối Internet lấy thêm đề xuất xếp giấy mới từ server nếu cần nâng cấp
    try {
      // Giả lập cấu trúc gọi hàm HTTP client
      print("Connecting to $baseUrl/models...");
    } catch (e) {
      print("Network error: $e");
    }
  }
}