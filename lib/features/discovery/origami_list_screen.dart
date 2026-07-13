import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import 'origami_detail_screen.dart';

class OrigamiListScreen extends StatefulWidget {
  final String userId;
  const OrigamiListScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<OrigamiListScreen> createState() => _OrigamiListScreenState();
}

class _HomeScreenState {}

class _OrigamiListScreenState extends State<OrigamiListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = ['All', 'Animals', 'Flowers', 'Toys'];
  final TextEditingController _searchController = TextEditingController();

  // 🟢 GIẢI PHÁP AN TOÀN: Truy vấn dữ liệu gốc trước, sau đó check trạng thái bảng favorites riêng để tránh lỗi ép kiểu Null
  Future<List<Map<String, dynamic>>> _loadOrigamiData() async {
    final db = await _dbHelper.database;

    // 1. Lấy danh sách mẫu gốc dựa trên Category và Search
    String query = 'SELECT * FROM origami_models WHERE 1=1';
    List<dynamic> whereArgs = [];

    if (_selectedCategory != 'All') {
      query += ' AND category = ?';
      whereArgs.add(_selectedCategory);
    }

    if (_searchQuery.isNotEmpty) {
      query += ' AND name LIKE ?';
      whereArgs.add('%$_searchQuery%');
    }

    final List<Map<String, dynamic>> rawItems = await db.rawQuery(query, whereArgs);

    // 2. Lấy toàn bộ các model_id mà user này đã thả tim để so khớp chống lỗi ép kiểu SQL
    final List<Map<String, dynamic>> favRecords = await db.query(
      'favorites',
      columns: ['model_id'],
      where: 'user_id = ?',
      whereArgs: [widget.userId],
    );

    // Chuyển danh sách fav thành Set<String> để tìm kiếm với tốc độ O(1)
    final Set<String> favModelIds = favRecords.map((f) => f['model_id'].toString()).toSet();

    // 3. Tiến hành map và bổ sung biến trạng thái is_fav một cách an toàn bằng code Dart
    return rawItems.map((item) {
      final String modelId = item['id']?.toString() ?? '';
      final Map<String, dynamic> mutableItem = Map<String, dynamic>.from(item);

      // Nếu ID nằm trong danh sách đã thích của User thì gán bằng 1, ngược lại gán bằng 0
      mutableItem['is_fav'] = favModelIds.contains(modelId) ? 1 : 0;
      return mutableItem;
    }).toList();
  }

  // Hàm xử lý đảo ngược trạng thái thả tim (Giữ nguyên logic chuẩn tài khoản)
  void _toggleFavoriteStatus(String modelId, int currentFavState) async {
    final db = await _dbHelper.database;
    if (currentFavState == 1) {
      await db.delete('favorites', where: 'user_id = ? AND model_id = ?', whereArgs: [widget.userId, modelId]);
    } else {
      await db.insert('favorites', {
        'id': '${widget.userId}_$modelId',
        'user_id': widget.userId,
        'model_id': modelId,
      });
    }
    setState(() {}); // Làm mới giao diện
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Origami Discovery'),
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search origami models...',
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.orange),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
                    : null,
                filled: true,
                fillColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: Colors.orange,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : (isDarkMode ? Colors.white70 : Colors.black87), fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                    onSelected: (bool selected) => setState(() => _selectedCategory = cat),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _loadOrigamiData(), // Gọi hàm nạp dữ liệu an toàn mới
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orange));
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Database Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                }

                final origamiItems = snapshot.data ?? [];
                if (origamiItems.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text('No origami models found.', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: MasonryGridView.builder(
                    gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    itemCount: origamiItems.length,
                    itemBuilder: (context, index) {
                      final item = origamiItems[index];
                      final String title = item['name'] ?? 'Unknown Name';
                      final String level = item['difficulty'] ?? 'Easy';
                      final String image = item['image_url'] ?? '';
                      final int duration = item['duration'] ?? 10;

                      double cardAspectRatio = index % 3 == 0 ? 0.7 : (title == 'Paper Rose' ? 1.5 : 1.0);

                      return GestureDetector(
                        onTap: () async {
                          final origamiModelInstance = OrigamiModel.fromMap(item);

                          // 🟢 TRUYỀN USERID VÀO CHI TIẾT: Sửa chỗ này để màn hình chi tiết nhận đúng userId tài khoản hiện tại
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrigamiDetailScreen(
                                model: origamiModelInstance,
                                userId: widget.userId, // ✨ Thêm tham số userId truyền sang màn chi tiết
                              ),
                            ),
                          );
                          setState(() {}); // Làm mới lại danh sách khi quay trở ra
                        },
                        child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 🟢 ĐÃ GỠ BỎ STACK & NÚT TRÁI TIM: Chỉ giữ lại khung ảnh nguyên bản gọn gàng
                              AspectRatio(
                                aspectRatio: cardAspectRatio,
                                child: image.isNotEmpty && image.startsWith('http')
                                    ? Image.network(image, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey[800], child: const Icon(Icons.image_not_supported_rounded, color: Colors.white30)))
                                    : Container(color: Colors.grey[800], child: const Icon(Icons.broken_image_rounded, color: Colors.white30)),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(level, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        Text('${duration}m', style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}