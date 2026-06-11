import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import '../discovery/origami_detail_screen.dart';

class AiSuggestionScreen extends StatefulWidget {
  final String imageName; // Nhận tên file ảnh truyền sang từ ScanScreen

  const AiSuggestionScreen({Key? key, required this.imageName}) : super(key: key);

  @override
  _AiSuggestionScreenState createState() => _AiSuggestionScreenState();
}

class _AiSuggestionScreenState extends State<AiSuggestionScreen> {
  bool _isAnalyzing = true;
  List<OrigamiModel> _suggestions = [];
  String _detectedName = 'Origami Crane'; // Tên hiển thị kết quả tiêu đề

  @override
  void initState() {
    super.initState();
    _runAiInference();
  }

  Future<void> _runAiInference() async {
    // Giả lập thời gian suy luận đặc trưng mất 2.5 giây
    await Future.delayed(const Duration(milliseconds: 2500));

    String targetModelId = 'm1'; // Mặc định ban đầu
    String lowerName = widget.imageName.toLowerCase();

    // Thuật toán AI giả lập: Đọc từ khóa trong tên file để quyết định đề xuất
    if (lowerName.contains('rose') || lowerName.contains('hoa') || lowerName.contains('hong')) {
      targetModelId = 'm2';
      _detectedName = 'Paper Rose';
    } else if (lowerName.contains('shuriken') || lowerName.contains('tieu') || lowerName.contains('star')) {
      targetModelId = 'm3';
      _detectedName = 'Origami Shuriken';
    } else {
      // Nếu là ảnh chụp ngẫu nhiên từ nút camera, AI chọn ngẫu nhiên để tạo sự sinh động
      List<String> mockIds = ['m1', 'm2', 'm3'];
      mockIds.shuffle();
      targetModelId = mockIds.first;

      if (targetModelId == 'm1') _detectedName = 'Origami Crane';
      if (targetModelId == 'm2') _detectedName = 'Paper Rose';
      if (targetModelId == 'm3') _detectedName = 'Origami Shuriken';
    }

    final db = await DatabaseHelper.instance.database;
    // ĐÃ SỬA: Tìm kiếm đúng model_id mà AI nhận diện được thay vì gán cứng m1
    final List<Map<String, dynamic>> maps = await db.query(
      'origami_models',
      where: 'id = ?',
      whereArgs: [targetModelId],
    );

    if (mounted) {
      setState(() {
        // Dùng từ khóa check an toàn từ dữ liệu Map
        _suggestions = maps.map((m) {
          return OrigamiModel(
            id: m['id']?.toString() ?? '',
            name: m['name']?.toString() ?? '',
            category: m['category']?.toString() ?? '',
            difficulty: m['difficulty']?.toString() ?? '',
            duration: int.tryParse(m['duration']?.toString() ?? '0') ?? 0,
            imageUrl: m['image_url']?.toString() ?? '',
            paperSize: m['paper_size']?.toString() ?? '',
          );
        }).toList();
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Processing Results')),
      body: _isAnalyzing
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)),
            const SizedBox(height: 16),
            Text(
              'Analyzing structural line properties...',
              style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey[700]),
            ),
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ĐÃ SỬA: Hiển thị tên biến động linh hoạt theo ảnh đã quét
            Text(
              'We found matches for: $_detectedName!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green[800]),
            ),
            const SizedBox(height: 16),
            Text('Suggested Learning Resource Tutorials:', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final item = _suggestions[index];
                  return Card(
                    elevation: 3,
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                            ? Image.network(item.imageUrl!, width: 40, height: 40, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.extension, color: Colors.orange))
                            : const Icon(Icons.extension, color: Colors.orange),
                      ),
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Category: ${item.category} • Difficulty: ${item.difficulty}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => OrigamiDetailScreen(model: item)),
                        );
                      },
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}