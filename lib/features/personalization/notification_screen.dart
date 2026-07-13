import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import '../discovery/origami_detail_screen.dart';

class NotificationScreen extends StatelessWidget {
  final String userId; // 🟢 Đmanager: Nhận userId từ ngoài vào

  const NotificationScreen({Key? key, required this.userId}) : super(key: key); // 🟢 Cập nhật Constructor

  // Danh sách thông báo mẫu theo đặc tả cấu trúc UI Component
  final List<Map<String, String>> _mockNotifications = const [
    {
      'id': 'n1',
      'title': 'New Tutorial Available!',
      'description': 'The master class for "Origami Crane" has been unlocked. Tap here to start folding now!',
      'model_id': 'm1',
      'timestamp': 'Just now'
    },
    {
      'id': 'n2',
      'title': 'System Optimization Success',
      'description': 'Local cache pipeline updated. You can now practice all unlocked tutorials completely offline.',
      'model_id': '',
      'timestamp': '2 hours ago'
    }
  ];

  // Hàm xử lý định tuyến nhảy màn hình (Deep-link Action Trigger)
  void _handleDeepLink(BuildContext context, String modelId) async {
    if (modelId.isEmpty) return;

    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> results = await db.query(
      'origami_models',
      where: 'id = ?',
      whereArgs: [modelId],
    );

    if (results.isNotEmpty && context.mounted) {
      final modelData = OrigamiModel.fromMap(results.first);
      // Chuyển hướng thẳng sang màn hình chi tiết sản phẩm kèm theo userId
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrigamiDetailScreen(
            model: modelData,
            userId: userId, // 🟢 ĐÃ SỬA: Truyền userId để màn hình chi tiết hoạt động chính xác
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _mockNotifications.length,
        itemBuilder: (context, index) {
          final item = _mockNotifications[index];
          final bool hasDeepLink = item['model_id']!.isNotEmpty;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: hasDeepLink ? () => _handleDeepLink(context, item['model_id']!) : null,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item['title']!,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.orange[800]),
                        ),
                        Text(
                          item['timestamp']!,
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['description']!,
                      style: const TextStyle(fontSize: 13.5, color: Colors.black87),
                    ),
                    if (hasDeepLink) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: const [
                          Text(
                            'Tap to View Tutorial',
                            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          Icon(Icons.chevron_right, color: Colors.blue, size: 16),
                        ],
                      )
                    ]
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}