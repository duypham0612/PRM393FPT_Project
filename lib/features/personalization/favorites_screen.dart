import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart'; // Đảm bảo import đúng file chứa class OrigamiModel
import '../discovery/origami_detail_screen.dart'; // Import màn hình Chi tiết để chuyển trang

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> _favModels = [];
  bool _isLoading = true;
  final String _currentUserId = "u_admin";

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Hàm tải danh sách yêu thích từ SQLite
  void _loadFavorites() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getFavoriteModels(_currentUserId);
    if (mounted) {
      setState(() {
        _favModels = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        // Tự động làm mới danh sách khi kéo màn hình xuống (Pull to refresh)
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFavorites,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : _favModels.isEmpty
          ? const Center(
        child: Text(
          'Chưa có mẫu Origami nào được thả tim.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: _favModels.length,
        itemBuilder: (context, index) {
          final item = _favModels[index];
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

              // --- ĐÃ KÍCH HOẠT HÀM BẤM XEM CHI TIẾT TẠI ĐÂY ---
              onTap: () async {
                // 1. Chuyển đổi dữ liệu Map từ DB thành đối tượng OrigamiModel Object
                final origamiModel = OrigamiModel(
                  id: item['id']?.toString() ?? '',
                  name: item['name']?.toString() ?? '',
                  category: item['category']?.toString() ?? '',
                  difficulty: item['difficulty']?.toString() ?? '',
                  duration: int.tryParse(item['duration']?.toString() ?? '0') ?? 0,
                  imageUrl: item['image_url']?.toString() ?? '',
                  paperSize: item['paper_size']?.toString() ?? '',
                );

                // 2. Chuyển sang màn hình Chi tiết và chờ kết quả trả về
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrigamiDetailScreen(model: origamiModel),
                  ),
                );

                // 3. Sau khi người dùng xem xong và bấm Back quay lại, tự động cập nhật lại danh sách
                // (Nếu người dùng vừa bấm bỏ thích ở bên trong, item đó sẽ lập tức biến mất khỏi danh sách)
                _loadFavorites();
              },
            ),
          );
        },
      ),
    );
  }
}