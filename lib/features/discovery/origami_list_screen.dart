import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import 'origami_detail_screen.dart';

class OrigamiListScreen extends StatefulWidget {
  @override
  _OrigamiListScreenState createState() => _OrigamiListScreenState();
}

class _OrigamiListScreenState extends State<OrigamiListScreen> {
  String _selectedCategory = 'All';
  List<OrigamiModel> _allModels = [];
  List<OrigamiModel> _filteredModels = [];
  bool _isLoading = true;

  final List<String> _categories = ['All', 'Animals', 'Flowers', 'Toys'];

  @override
  void initState() {
    super.initState();
    _loadModels();
  }

  Future<void> _loadModels() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('origami_models');

    setState(() {
      _allModels = maps.map((m) => OrigamiModel.fromMap(m)).toList();
      _filteredModels = _allModels;
      _isLoading = false;
    });
  }

  void _filterModels(String category) {
    setState(() {
      _selectedCategory = category;
      if (category == 'All') {
        _filteredModels = _allModels;
      } else {
        _filteredModels = _allModels.where((m) => m.category == category).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Origami Discovery')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.orange))
          : Column(
        children: [
          // Filter Rails (Category Chips)
          Container(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: Colors.orange,
                    onSelected: (_) => _filterModels(cat),
                  ),
                );
              },
            ),
          ),
          // Catalog Grid
          Expanded(
            child: _filteredModels.isEmpty
                ? Center(child: Text('No models found in this category.'))
                : GridView.builder(
              padding: EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _filteredModels.length,
              itemBuilder: (context, index) {
                final model = _filteredModels[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => OrigamiDetailScreen(model: model)),
                    );
                  },
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- SỬA KHỐI HIỂN THỊ ẢNH ĐẠI DIỆN Ở ĐÂY ---
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                            ),
                            child: model.imageUrl != null && model.imageUrl!.isNotEmpty
                                ? ClipRRect(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                              child: Image.network(
                                model.imageUrl!,
                                fit: BoxFit.cover, // Ảnh phủ kín phần bên trên của thẻ Card
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return const Center(
                                    child: CircularProgressIndicator(color: Colors.orange),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                                  );
                                },
                              ),
                            )
                                : const Center(
                              child: Icon(Icons.insert_photo, size: 40, color: Colors.grey),
                            ),
                          ),
                        ),
                        // --- KẾT THÚC KHỐI SỬA ẢNH ---
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(model.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(model.difficulty, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                                  Text('${model.duration}m', style: TextStyle(color: Colors.orange, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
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