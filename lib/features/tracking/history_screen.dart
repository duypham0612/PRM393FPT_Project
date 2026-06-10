import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';

class HistoryScreen extends StatefulWidget {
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
    // Thực hiện lệnh JOIN hai bảng để lấy tên của mẫu giấy tương ứng với ID
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT h.*, m.name as model_name, m.difficulty
      FROM learning_history h
      JOIN origami_models m ON h.model_id = m.id
      ORDER BY h.updated_at DESC
    ''');

    setState(() {
      _historyLogs = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Learning History Details'),
        backgroundColor: Colors.orange,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _historyLogs.isEmpty
          ? Center(child: Text('No historical logs found.'))
          : ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: _historyLogs.length,
        itemBuilder: (context, index) {
          final log = _historyLogs[index];
          return Card(
            elevation: 2,
            margin: EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange[100],
                child: Icon(Icons.history, color: Colors.orange),
              ),
              title: Text(log['model_name'] ?? 'Unknown Model',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Timestamp: ${log['updated_at']?.substring(0, 16)}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log['status'] ?? 'COMPLETED',
                      style: TextStyle(color: Colors.green[800], fontSize: 12),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text('Diff: ${log['difficulty']}', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}