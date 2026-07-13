import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../dashboard/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key); // 🟢 Thêm key chuẩn Flutter

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _HomeScreenState {}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  _checkAuthentication() async {
    // Giả lập thời gian loading kiểm tra session hệ thống (3 giây)
    await Future.delayed(const Duration(seconds: 3));

    // LƯU Ý: Hiện tại đang là false để app luôn nhảy vào màn LoginScreen cho bạn demo.
    // Nếu đổi thành true, app sẽ tự động đăng nhập thẳng vào HomeScreen.
    bool hasToken = false;

    if (hasToken) {
      // 🟢 SỬA TẠI ĐÂY: Truyền userId dự phòng (ví dụ 'user_A') để không bị lỗi compile gạch đỏ
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen(userId: 'user_A')),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber[50],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.layers, size: 100, color: Colors.orange),
            const SizedBox(height: 20),
            Text(
              'OriScan - AI Origami Learning',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange[800]),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)),
          ],
        ),
      ),
    );
  }
}