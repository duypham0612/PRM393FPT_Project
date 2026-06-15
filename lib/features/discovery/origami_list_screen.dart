import 'dart:convert';
import 'package:flutter/material.dart';
// 🟢 BƯỚC 1: Import thư viện lưới so le
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import 'origami_detail_screen.dart';

class OrigamiListScreen extends StatefulWidget {
  const OrigamiListScreen({super.key});

  @override
  State<OrigamiListScreen> createState() => _OrigamiListScreenState();
}

class _OrigamiListScreenState extends State<OrigamiListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = ['All', 'Animals', 'Flowers', 'Toys'];
  final TextEditingController _searchController = TextEditingController();

  Future<List<Map<String, dynamic>>> _loadOrigamiFromDB() async {
    final db = await _dbHelper.database;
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

    return await db.rawQuery(query, whereArgs);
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
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search origami models...',
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.orange),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
                    : null,
                filled: true,
                fillColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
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
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : (isDarkMode ? Colors.white70 : Colors.black87),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _loadOrigamiFromDB(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Database Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                  );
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

                // 🟢 BƯỚC 2: Sử dụng MasonryGridView hiển thị lưới so le tự động
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: MasonryGridView.builder(
                    gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // Chia lưới thành 2 cột
                    ),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    itemCount: origamiItems.length,
                    itemBuilder: (context, index) {
                      final item = origamiItems[index];

                      final String title = item['name'] ?? 'Unknown Name';
                      final String level = item['difficulty'] ?? 'Easy';
                      final String image = item['image_url'] ?? '';
                      final int duration = item['duration'] ?? 10;
                      final String time = '${duration}m';

                      // 🟢 BƯỚC 3: Cấu hình Tỷ lệ khung hình (AspectRatio = Rộng / Cao)
                      // - Khung hình vuông 1x1: tỷ lệ là 1.0 (Rộng bằng Cao)
                      // - Khung dọc dài 1x2 (Cao gấp đôi): tỷ lệ là 0.65 đến 0.7 (Rộng bằng ~0.7 lần Cao)
                      // - Khung ngang dẹt 2x1 (Rộng gấp đôi): tỷ lệ là 1.5 đến 1.7 (Rộng gấp ~1.5 lần Cao)
                      double cardAspectRatio = 1.0; // Mặc định là hình vuông 1x1

                      if (title == 'Origami Crane') {
                        cardAspectRatio = 0.7; // Khung dọc 1x2 (Dáng cao tôn dáng hạc)
                      } else if (title == 'Paper Rose') {
                        cardAspectRatio = 1.5; // Khung ngang dẹt 2x1 (Dáng rộng cho hoa hồng)
                      } else {
                        // Bạn cũng có thể thiết lập tỷ lệ ngẫu nhiên/xen kẽ hoặc dựa theo ID nếu muốn
                        cardAspectRatio = index % 3 == 0 ? 0.7 : (index % 3 == 1 ? 1.5 : 1.0);
                      }

                      return GestureDetector(
                        onTap: () {
                          final origamiModelInstance = OrigamiModel.fromMap(item);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrigamiDetailScreen(
                                model: origamiModelInstance,
                              ),
                            ),
                          );
                        },
                        child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Sử dụng AspectRatio thay thế cho SizedBox cố định height ban đầu
                              AspectRatio(
                                aspectRatio: cardAspectRatio,
                                child: image.isNotEmpty && image.startsWith('http')
                                    ? Image.network(
                                  image,
                                  fit: BoxFit.cover, // Đảm bảo hình ảnh lấp đầy khung mà không bị bóp méo hình dạng
                                  errorBuilder: (c, e, s) => Container(
                                    color: Colors.grey[800],
                                    child: const Icon(Icons.image_not_supported_rounded, color: Colors.white30),
                                  ),
                                )
                                    : Container(
                                  color: Colors.grey[800],
                                  child: const Icon(Icons.broken_image_rounded, color: Colors.white30),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(level, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        Text(
                                          time,
                                          style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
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