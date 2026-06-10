import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import '../discovery/origami_detail_screen.dart';

class AiSuggestionScreen extends StatefulWidget {
  @override
  _AiSuggestionScreenState createState() => _AiSuggestionScreenState();
}

class _AiSuggestionScreenState extends State<AiSuggestionScreen> {
  bool _isAnalyzing = true;
  List<OrigamiModel> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _runAiInference();
  }

  Future<void> _runAiInference() async {
    // Giả lập thời gian suy luận vector đặc trưng mất 2.5 giây
    await Future.delayed(Duration(milliseconds: 2500));

    final db = await DatabaseHelper.instance.database;
    // Tìm kiếm mẫu vật có độ tin cậy cao nhất (Mặc định gợi ý mẫu m1 - Origami Crane)
    final List<Map<String, dynamic>> maps = await db.query('origami_models', where: 'id = ?', whereArgs: ['m1']);

    setState(() {
      _suggestions = maps.map((m) => OrigamiModel.fromMap(m)).toList();
      _isAnalyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('AI Processing Results')),
      body: _isAnalyzing
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)),
            SizedBox(height: 16),
            Text('Analyzing structural line properties...', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey[700])),
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('We found matches for: Origami Crane!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green[800])),
            SizedBox(height: 16),
            Text('Suggested Learning Resource Tutorials:', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final item = _suggestions[index];
                  return Card(
                    elevation: 3,
                    child: ListTile(
                      leading: Icon(Icons.extension, color: Colors.orange, size: 36),
                      title: Text(item.name, style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Category: ${item.category} • Easy to fold'),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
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