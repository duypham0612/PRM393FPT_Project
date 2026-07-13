import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'sync_screen.dart';
import 'package:image_picker/image_picker.dart';
import '../../main.dart';

class ProgressScreen extends StatefulWidget {
  final String userId;

  const ProgressScreen({super.key, required this.userId});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _avatarPath; // 🟢 ĐÃ THÊM: Biến lưu đường dẫn ảnh đại diện

  // 🟢 ĐÃ THÊM: Logic chọn ảnh từ thư viện, tối ưu kích thước ảnh cho mobile
  Future<void> _pickAvatar() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Giảm chất lượng xuống 70% để tối ưu bộ nhớ
        maxWidth: 400,    // Giới hạn chiều rộng avatar tối đa 400px
      );

      if (image != null) {
        if (!mounted) return;

        setState(() {
          _avatarPath = image.path;
        });

        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã cập nhật ảnh đại diện thành công!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      debugPrint("Lỗi khi chọn ảnh đại diện: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isUserA = widget.userId == 'user_A';

    return Scaffold(
      appBar: AppBar(title: const Text('User Profile'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
        child: Center(
          child: Column(
            children: [
              // 🟢 ĐÃ HOÀN THIỆN: Khối hiển thị và tương tác Avatar
              GestureDetector(
                onTap: _pickAvatar,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.orange.shade100,
                      backgroundImage: _avatarPath != null ? FileImage(File(_avatarPath!)) : null,
                      child: _avatarPath == null
                          ? const Icon(Icons.person, size: 55, color: Colors.orange)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tên hiển thị động theo userId
              Text(
                isUserA ? 'Hào Origami Master' : 'Guest Origami Master',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),

              // Email động theo userId
              Text(
                isUserA ? 'hao.origami@kamicraft.com' : 'guest.origami@kamicraft.com',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 35),
              const Divider(),
              const SizedBox(height: 15),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your Origami Statistics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Khối số liệu thống kê
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OrigamiStatItem(
                        label: 'Models Folded',
                        value: isUserA ? '12' : '3',
                        color: Colors.orange,
                      ),
                      OrigamiStatItem(
                        label: 'Total Time',
                        value: isUserA ? '180 mins' : '25 mins',
                        color: Colors.blue,
                      ),
                      OrigamiStatItem(
                        label: 'Rank',
                        value: isUserA ? 'Expert' : 'Beginner',
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Nút bấm đồng bộ dữ liệu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.sync_rounded),
                  label: const Text('Confirm & Sync Logs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SyncScreen(userId: widget.userId),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget con phục vụ hiển thị từng cột số liệu thống kê (Tối ưu Rebuild)
class OrigamiStatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const OrigamiStatItem({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}