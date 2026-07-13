import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import '../discovery/origami_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final String userId;
  const FavoritesScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> _favModels = [];
  bool _isLoading = true;
  String? _lastLoadedUserId; // 🟢 Theo dõi ID tài khoản để tránh loop vô hạn

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Hàm tải danh sách yêu thích từ SQLite
  void _loadFavorites() async {
    _lastLoadedUserId = widget.userId;
    final data = await DatabaseHelper.instance.getFavoriteModels(widget.userId);
    if (mounted) {
      setState(() {
        _favModels = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🟢 MẸO TRIỆT TIÊU LỖI: Cứ mỗi lần người dùng bấm Tab chuyển sang màn hình này,
    // Hàm build sẽ kích hoạt lại để kiểm tra SQLite xem có gì thay đổi không.
    if (_lastLoadedUserId != widget.userId) {
      _loadFavorites();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            // Cho phép người dùng bấm reload thủ công nếu muốn
            onPressed: _loadFavorites,
          )
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // 🟢 Ép buộc gọi thẳng từ SQLite trong luồng build để đồng bộ thời gian thực
        future: DatabaseHelper.instance.getFavoriteModels(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _favModels.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }

          final currentFavs = snapshot.data ?? _favModels;

          if (currentFavs.isEmpty) {
            return const Center(
              child: Text(
                'Chưa có mẫu Origami nào được thả tim.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: currentFavs.length,
            itemBuilder: (context, index) {
              final item = currentFavs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: item['image_url'] != null && item['image_url'].toString().isNotEmpty
                        ? Image.network(
                      item['image_url'],
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 40),
                    )
                        : const Icon(Icons.image, size: 40),
                  ),
                  title: Text(
                    item['name'] ?? 'Không rõ tên',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Độ khó: ${item['difficulty'] ?? 'Dễ'} • ${item['duration'] ?? 0} phút'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: () async {
                    final origamiModel = OrigamiModel(
                      id: item['id']?.toString() ?? '',
                      name: item['name']?.toString() ?? '',
                      category: item['category']?.toString() ?? '',
                      difficulty: item['difficulty']?.toString() ?? '',
                      duration: int.tryParse(item['duration']?.toString() ?? '0') ?? 0,
                      imageUrl: item['image_url']?.toString() ?? '',
                      paperSize: item['paper_size']?.toString() ?? '',
                    );

                    // Chuyển sang màn hình Chi tiết và truyền userId sang để có thể hủy thả tim nếu muốn
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrigamiDetailScreen(model: origamiModel, userId: widget.userId),
                      ),
                    );

                    // Khi xem chi tiết xong bấm back ra, làm mới danh sách ngay lập tức
                    _loadFavorites();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}