import 'package:flutter/material.dart';
import '../../main.dart';
import '../auth/login_screen.dart';
import '../discovery/origami_list_screen.dart';
import '../personalization/favorites_screen.dart';
import '../tracking/progress_screen.dart';
import '../ai_scan/scan_screen.dart';
import '../personalization/notification_screen.dart';
import '../tracking/history_screen.dart';

class HomeScreen extends StatefulWidget {
  // 🟢 BƯỚC 1: Khai báo tham số nhận vào từ màn hình Đăng Nhập
  final String userId;

  const HomeScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late List<Widget> _children;

  @override
  void initState() {
    super.initState();
    // 🟢 BƯỚC 2: Khởi tạo danh sách màn hình con và truyền widget.userId vào các màn hình cần đồng bộ dữ liệu
    _children = [
      HomeDashboardView(userId: widget.userId),
      OrigamiListScreen(userId: widget.userId), // Thêm tham số userId vào đây nếu màn list có lọc dữ liệu theo user
      FavoritesScreen(userId: widget.userId),   // Bạn có thể truyền widget.userId sang đây để lấy danh sách yêu thích chuẩn
      ProgressScreen(userId: widget.userId),    // 🔴 TRUYỀN widget.userId VÀO ĐÂY ĐỂ MÀN PROFILE/SYNC ĐỒNG BỘ ĐÚNG TÀI KHOẢN
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _children[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeDashboardView extends StatelessWidget {
  // 🟢 Khai báo nhận userId tại View Dashboard nếu cần dùng để hiển thị lời chào tên User
  final String userId;

  const HomeDashboardView({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kami Craft Dashboard'),
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              color: isDarkMode ? Colors.amber : Colors.orange,
            ),
            tooltip: 'Chuyển chế độ màu',
            onPressed: () {
              themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications, color: isDarkMode ? Colors.white : Colors.black87),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationScreen(userId: userId)));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Đăng xuất tài khoản',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Xác nhận đăng xuất'),
                  content: const Text('Bạn có chắc chắn muốn thoát tài khoản hiện tại ra ngoài không?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (route) => false,
                        );
                      },
                      child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Hello, Origami Master!',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87
                )
            ),
            // Thêm dòng text nhỏ hiển thị ID dưới lời chào để dễ dàng kiểm tra khi đi chấm điểm demo
            Text(
                'User ID: $userId',
                style: const TextStyle(fontSize: 12, color: Colors.grey)
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => ScanScreen(userId: userId)));
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: isDarkMode ? const Color(0xFF2C1F11) : Colors.orange[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange)
                ),
                child: Row(
                  children: [
                    Icon(Icons.camera_alt, size: 40, color: isDarkMode ? Colors.orange[400] : Colors.orange[800]),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Quick Scan Tool',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDarkMode ? Colors.orange[300] : Colors.orange[900]
                              )
                          ),
                          Text(
                              'Trigger hardware viewport scanner instantly',
                              style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[700], fontSize: 13)
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
                'Activity Tracking Shortcuts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black87)
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.history, color: Colors.blue),
              title: Text('Learning History Log', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
              subtitle: Text('Review unfinished operational loops states', style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(userId: userId)));
              },
            ),
          ],
        ),
      ),
    );
  }
}