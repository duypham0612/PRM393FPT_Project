import 'package:flutter/material.dart';
import 'package:kami_craft/core/database/database_helper.dart';

class SyncScreen extends StatefulWidget {
  final String userId; // 🟢 ĐÃ SỬA: Thêm thuộc tính userId

  const SyncScreen({Key? key, required this.userId}) : super(key: key); // 🟢 Sửa constructor

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  int _unsyncedCount = 0;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _countUnsyncedData();
  }

  Future<void> _countUnsyncedData() async {
    final db = await DatabaseHelper.instance.database;
    // 🟢 ĐÃ SỬA: Chỉ đếm các bản ghi chưa sync của riêng tài khoản này
    final List<Map<String, dynamic>> maps = await db.query(
        'learning_history',
        where: 'is_synced = ? AND user_id = ?',
        whereArgs: [0, widget.userId]
    );
    if (mounted) {
      setState(() {
        _unsyncedCount = maps.length;
      });
    }
  }

  void _triggerManualSync() async {
    setState(() => _isSyncing = true);

    await Future.delayed(const Duration(seconds: 2));

    final db = await DatabaseHelper.instance.database;
    // 🟢 ĐÃ SỬA: Chỉ cập nhật trạng thái đã sync cho dữ liệu của chính user này
    await db.update(
        'learning_history',
        {'is_synced': 1},
        where: 'is_synced = ? AND user_id = ?',
        whereArgs: [0, widget.userId]
    );

    await _countUnsyncedData();
    if (mounted) {
      setState(() => _isSyncing = false);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Offline data merged into simulation environment safely!'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm & Sync')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.amber[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber)
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.amber[900]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Running in Local Caching Mode. App will prioritize saving logs onto local storage system.',
                      style: TextStyle(color: Colors.amber[900], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Icon(Icons.storage, size: 60, color: Colors.blueGrey),
                    const SizedBox(height: 12),
                    const Text('Local Cached Log Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      '$_unsyncedCount items waiting for cloud pipeline',
                      style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
              ),
              icon: _isSyncing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.refresh, color: Colors.white),
              label: Text(_isSyncing ? 'Processing Handshake...' : 'Manual Retry Sync',
                  style: const TextStyle(fontSize: 16, color: Colors.white)),
              onPressed: _isSyncing ? null : _triggerManualSync,
            )
          ],
        ),
      ),
    );
  }
}