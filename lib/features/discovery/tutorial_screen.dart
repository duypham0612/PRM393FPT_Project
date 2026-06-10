import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';

class TutorialScreen extends StatefulWidget {
  final String modelId;
  TutorialScreen({required this.modelId});

  @override
  _TutorialScreenState createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  List<Map<String, dynamic>> _steps = [];
  int _currentStepIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTutorialSteps();
  }

  _loadTutorialSteps() async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
        'tutorials',
        where: 'model_id = ?',
        whereArgs: [widget.modelId],
        orderBy: 'step_number ASC'
    );
    setState(() {
      _steps = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.orange)));
    if (_steps.isEmpty) return Scaffold(body: Center(child: Text('No tutorial steps found.')));

    final currentStep = _steps[_currentStepIndex];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text('Step ${_currentStepIndex + 1} of ${_steps.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- KHỐI HIỂN THỊ ẢNH HƯỚNG DẪN TỪNG BƯỚC ĐÃ ĐƯỢC SỬA ---
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: currentStep['media_url'] != null && currentStep['media_url'].isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    currentStep['media_url'],
                    fit: BoxFit.contain, // Giữ nguyên tỷ lệ ảnh chụp màn hình không lo bị méo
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
                            Text('Không thể tải ảnh', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    },
                  ),
                )
                    : const Center(
                  child: Icon(Icons.insert_photo, size: 60, color: Colors.grey),
                ),
              ),
            ),
            SizedBox(height: 20),
            // Khối hiển thị chữ hướng dẫn
            Text(
              currentStep['caption'],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            // Khối các nút điều hướng chuyển bước
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  child: Text('Previous'),
                  onPressed: _currentStepIndex > 0 ? () {
                    setState(() => _currentStepIndex--);
                  } : null,
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: Text(_currentStepIndex == _steps.length - 1 ? 'Finish' : 'Next Step', style: TextStyle(color: Colors.white)),
                  onPressed: () async {
                    if (_currentStepIndex < _steps.length - 1) {
                      setState(() => _currentStepIndex++);
                    } else {
                      // Bước cuối cùng: Lưu lịch sử học Offline
                      final dbLocal = await DatabaseHelper.instance.database;
                      await dbLocal.insert('learning_history', {
                        'id': DateTime.now().millisecondsSinceEpoch.toString(),
                        'user_id': 'current_user_id',
                        'model_id': widget.modelId,
                        'status': 'COMPLETED',
                        'updated_at': DateTime.now().toIso8601String(),
                        'is_synced': 0
                      });

                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tutorial Completed! Progress saved offline.')));
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}