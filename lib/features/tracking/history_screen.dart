import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  final String userId; // 🟢 ĐÃ SỬA: Nhận userId từ ngoài vào

  const HistoryScreen({Key? key, required this.userId}) : super(key: key); // 🟢 Sửa constructor

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _historyLogs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetailedHistory();
  }

  Future<void> _loadDetailedHistory() async {
    final db = await DatabaseHelper.instance.database;
    // 🟢 ĐÃ SỬA: Thêm điều kiện WHERE h.user_id = ? để chỉ lấy lịch sử của chính user này
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT h.*, m.name as model_name, m.difficulty
      FROM learning_history h
      JOIN origami_models m ON h.model_id = m.id
      WHERE h.user_id = ?
      ORDER BY h.updated_at DESC
    ''', [widget.userId]);

    if (mounted) {
      setState(() {
        _historyLogs = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning History Details'),
        backgroundColor: Colors.orange,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : _historyLogs.isEmpty
          ? const Center(child: Text('No historical logs found.'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _historyLogs.length,
        itemBuilder: (context, index) {
          final log = _historyLogs[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange[100],
                child: const Icon(Icons.history, color: Colors.orange),
              ),
              title: Text(log['model_name'] ?? 'Unknown Model',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Timestamp: ${log['updated_at']?.substring(0, 16)}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log['status'] ?? 'COMPLETED',
                      style: TextStyle(color: Colors.green[800], fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Diff: ${log['difficulty']}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}