import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';

void main() {
  runApp(const MyApp());
}

// Định nghĩa một ValueNotifier toàn cục để các màn hình khác gọi lệnh đổi màu dễ dàng
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<String?> avatarNotifier = ValueNotifier<String?>(null);
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sử dụng ValueListenableBuilder để tự động vẽ lại giao diện khi themeNotifier thay đổi
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, currentMode, __) {
        return MaterialApp(
          title: 'KamiCraft Mobile App',
          debugShowCheckedModeBanner: false,

          // Khai báo đồng thời cả 2 bộ theme
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode, // Chế độ hiện tại (light hoặc dark)

          home: const LoginScreen(),
        );
      },
    );
  }
}