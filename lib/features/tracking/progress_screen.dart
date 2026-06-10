import 'package:flutter/material.dart';
import 'package:kami_craft/core/database/database_helper.dart';
import 'package:kami_craft/models/history_model.dart';
import 'package:kami_craft/features/tracking/sync_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  _ProgressScreenState createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<HistoryModel> _historyList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT h.id, h.model_id, h.status, h.updated_at, m.name as model_name
      FROM learning_history h
      JOIN origami_models m ON h.model_id = m.id
      ORDER BY h.updated_at DESC
    ''');

    setState(() {
      _historyList = results.map((map) => HistoryModel(
        id: map['id'] ?? '',
        modelId: map['model_id'] ?? '',
        modelName: map['model_name'] ?? 'Unknown',
        status: map['status'] ?? 'COMPLETED',
        updatedAt: map['updated_at'] ?? '',
      )).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SyncScreen()),
              );
            },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.stars, size: 50, color: Colors.orange),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Learning Status Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Total models completed: ${_historyList.length}', style: TextStyle(color: Colors.grey[700])),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Learning History Track', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: _historyList.isEmpty
                  ? const Center(child: Text('You haven\'t completed any models yet.'))
                  : ListView.builder(
                itemCount: _historyList.length,
                itemBuilder: (context, index) {
                  final item = _historyList[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green),
                      title: Text(item.modelName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Completed at: ${item.updatedAt.length > 10 ? item.updatedAt.substring(0, 10) : item.updatedAt}'),
                      trailing: Chip(label: Text(item.status), backgroundColor: Colors.green[50]),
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