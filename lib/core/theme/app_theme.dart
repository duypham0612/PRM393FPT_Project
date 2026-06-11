import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Colors.orange;

  // --- 1. CẤU HÌNH LIGHT MODE (GIAO DIỆN SÁNG) ---
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primarySwatch: Colors.orange,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: const Color(0xFFFDFDFD),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black87),
        titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // --- 2. CẤU HÌNH DARK MODE (GIAO DIỆN TỐI) ---
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark, // Chuyển hệ thống màu sang dạng tối
      primarySwatch: Colors.orange,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: const Color(0xFF121212), // Nền đen mờ cao cấp
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
        // ĐÃ SỬA: Đổi từ Colors.whiteED thành Colors.white để hết lỗi đỏ
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E1E1E), // Thẻ danh sách màu xám tối
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}