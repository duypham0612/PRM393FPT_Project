import 'package:flutter/material.dart';
import 'core/database/database_helper.dart';
import 'features/auth/splash_screen.dart';

void main() async {
  // Đảm bảo các dịch vụ hệ thống của Flutter được khởi tạo trước khi gọi database
  WidgetsFlutterBinding.ensureInitialized();

  // Kích hoạt gọi instance để SQLite tự động tạo các bảng và chèn dữ liệu mẫu
  await DatabaseHelper.instance.database;

  runApp(const KamiCraftApp());
}

class KamiCraftApp extends StatelessWidget {
  const KamiCraftApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KamiCraft Mobile App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 1,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      // Chỉ định màn hình khởi đầu theo Screenflow của tài liệu
      home: SplashScreen(),
    );
  }
}