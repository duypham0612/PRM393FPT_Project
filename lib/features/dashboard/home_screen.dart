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
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _children = [
    HomeDashboardView(),
    OrigamiListScreen(),
    FavoritesScreen(),
    ProgressScreen(),
  ];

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
  const HomeDashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ĐÃ THÊM: Kiểm tra trạng thái màu hiện tại của hệ thống để đồng bộ Icon
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kami Craft Dashboard'),
        // TỰ ĐỘNG ĐỒNG BỘ: Đổi màu chữ/màu nền AppBar theo giao diện sáng tối tự nhiên
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        actions: [
          // 1. ĐÃ THÊM: Nút công tắc chuyển đổi Dark Mode / Light Mode
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              color: isDarkMode ? Colors.amber : Colors.orange,
            ),
            tooltip: 'Chuyển chế độ màu',
            onPressed: () {
              // Gán giá trị mới cho notifier toàn cục để kích hoạt đổi màu toàn app
              themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
            },
          ),

          // 2. GIỮ NGUYÊN: Nút mở màn hình thông báo của bạn
          IconButton(
            icon: Icon(Icons.notifications, color: isDarkMode ? Colors.white : Colors.black87),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationScreen()));
            },
          ),

          // 3. ĐÃ THÊM: Nút Đăng xuất (Log out) kèm hộp thoại xác nhận rất chuyên nghiệp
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
                      onPressed: () => Navigator.pop(context), // Đóng hộp thoại nếu bấm Hủy
                      child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      onPressed: () {
                        Navigator.pop(context); // Đóng pop-up

                        // Điều hướng dứt điểm, xóa hàng đợi để quay về màn hình Login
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
            // TỰ ĐỘNG ĐỒNG BỘ: Đổi màu chữ tự động dựa trên nền sáng/tối để không bị lem màu
            Text(
                'Hello, Origami Master!',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87
                )
            ),
            const SizedBox(height: 16),

            // Grid Menu: Quick Scan Tool Block
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  // Điều chỉnh màu sắc khối quét ảnh mềm mại hơn khi ở Dark Mode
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

            // Grid Menu: Lịch sử học
            ListTile(
              leading: const Icon(Icons.history, color: Colors.blue),
              title: Text('Learning History Log', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
              subtitle: Text('Review unfinished operational loops states', style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}