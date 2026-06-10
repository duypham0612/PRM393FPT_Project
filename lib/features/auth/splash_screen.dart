import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../dashboard/home_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  _checkAuthentication() async {
    // Giả lập thời gian loading kiểm tra session hệ thống (3 giây)
    await Future.delayed(Duration(seconds: 3));

    bool hasToken = false; // Đổi thành true để test trường hợp đã login thành công trước đó
    if (hasToken) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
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
            Icon(Icons.layers, size: 100, color: Colors.orange), // Thay bằng Image asset logo nếu có
            SizedBox(height: 20),
            Text(
              'OriScan - AI Origami Learning',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange[800]),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)),
          ],
        ),
      ),
    );
  }
}