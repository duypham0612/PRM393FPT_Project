import 'package:flutter/material.dart';
import '../../models/origami_model.dart';
import '../../core/database/database_helper.dart'; // Import DatabaseHelper để tương tác SQLite
import 'tutorial_screen.dart';

class OrigamiDetailScreen extends StatefulWidget {
  final OrigamiModel model;

  const OrigamiDetailScreen({Key? key, required this.model}) : super(key: key);

  @override
  State<OrigamiDetailScreen> createState() => _OrigamiDetailScreenState();
}

class _OrigamiDetailScreenState extends State<OrigamiDetailScreen> {
  bool _isFavorite = false;
  final String _currentUserId = "u_admin"; // Sử dụng tài khoản admin mặc định

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus(); // Kiểm tra trạng thái tim ngay khi mở màn hình
  }

  // Hàm kiểm tra xem trong database mẫu này đã được thả tim chưa
  void _checkFavoriteStatus() async {
    bool fav = await DatabaseHelper.instance.isFavorite(_currentUserId, widget.model.id);
    if (mounted) {
      setState(() {
        _isFavorite = fav;
      });
    }
  }

  // Hàm xử lý khi người dùng ấn vào nút Thả tim
  void _toggleFavorite() async {
    bool newStatus = await DatabaseHelper.instance.toggleFavorite(_currentUserId, widget.model.id);
    setState(() {
      _isFavorite = newStatus;
    });

    // Hiện thông báo SnackBar nhanh dưới màn hình
    ScaffoldMessenger.of(context).removeCurrentSnackBar(); // Xóa nhanh snackbar cũ nếu có
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newStatus ? 'Đã thêm vào danh sách yêu thích!' : 'Đã xóa khỏi danh sách yêu thích!'),
        duration: const Duration(seconds: 1),
        backgroundColor: newStatus ? Colors.green : Colors.grey[700],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.model.name),
        actions: [
          // NÚT ICON TRÁI TIM ĐÃ ĐƯỢC ĐỔI SANG DẠNG ĐỘNG
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null, // Nếu thích thì đổi màu đỏ rực
            ),
            onPressed: _toggleFavorite, // Gọi hàm đảo ngược và lưu database
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- KHỐI HIỂN THỊ ẢNH BÌA CHI TIẾT ---
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.orange[50],
            ),
            child: widget.model.imageUrl != null && widget.model.imageUrl!.isNotEmpty
                ? Image.network(
              widget.model.imageUrl!,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Colors.orange),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Không thể tải ảnh bìa', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              },
            )
                : const Center(
              child: Icon(Icons.insert_photo, size: 80, color: Colors.orange),
            ),
          ),
          // --- KẾT THÚC KHỐI SỬA ẢNH ---

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.model.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Chip(label: Text('Difficulty: ${widget.model.difficulty}')),
                    const SizedBox(width: 10),
                    Chip(label: Text('Time: ${widget.model.duration} mins')),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Materials Required:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('• Paper Dimensions: ${widget.model.paperSize}', style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Start folding', style: TextStyle(fontSize: 18, color: Colors.white)),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => TutorialScreen(modelId: widget.model.id)));
              },
            ),
          )
        ],
      ),
    );
  }
}