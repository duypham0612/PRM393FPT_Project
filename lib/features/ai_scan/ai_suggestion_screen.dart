import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/database/database_helper.dart';
import '../../models/origami_model.dart';
import '../discovery/origami_detail_screen.dart';

class AiSuggestionScreen extends StatefulWidget {
  final XFile imageFile;

  const AiSuggestionScreen({super.key, required this.imageFile});

  @override
  State<AiSuggestionScreen> createState() => _AiSuggestionScreenState();
}

class _AiSuggestionScreenState extends State<AiSuggestionScreen> {
  bool _isAnalyzing = true;
  String _errorMessage = '';
  List<OrigamiModel> _suggestions = [];
  String _detectedName = '';
  bool _isGeneratedModel = false;
  List<dynamic> _generatedSteps = [];

  static const String _geminiApiKey = 'AQ.Ab8RN6LCxk9F9wii06tnDU7kyaamuNsHWzIa3_fYUKNJo0honQ';

  @override
  void initState() {
    super.initState();
    _processImageWithGemini();
  }

  Future<void> _processImageWithGemini() async {
    try {
      // THAY ĐỔI CHIẾN LƯỢC: Sử dụng gemini-2.5-flash - dòng mô hình thế hệ mới
      // Giúp khắc phục triệt để lỗi chặn phân vùng của các tài khoản miễn phí.
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _geminiApiKey,
      );

      final imageBytes = await widget.imageFile.readAsBytes();
      final imagePart = DataPart('image/jpeg', imageBytes);

      final prompt = TextPart('''
        Analyze this image. Identify the origami or paper craft model.
        Check if it matches any of these specific models exactly: "Origami Crane", "Paper Rose", "Origami Shuriken".
        
        If it matches Origami Crane, set matched_id to "m1".
        If it matches Paper Rose, set matched_id to "m2".
        If it matches Origami Shuriken, set matched_id to "m3".
        
        If it does NOT match m1, m2, or m3, you must set matched_id to "generated" and create a dynamic 3-step tutorial for it.
        
        Return ONLY a raw JSON object string with this format. Do not use markdown backticks:
        {
          "matched_id": "m1 or generated",
          "name": "Model Name",
          "category": "Animals",
          "difficulty": "Easy",
          "duration": 10,
          "steps": [
            {"step_number": 1, "caption": "Step 1 text"},
            {"step_number": 2, "caption": "Step 2 text"},
            {"step_number": 3, "caption": "Step 3 text"}
          ]
        }
      ''');

      final response = await model.generateContent([
        Content.multi([prompt, imagePart])
      ]);

      final responseText = response.text;
      if (responseText == null || responseText.isEmpty) {
        throw Exception('Empty response from AI');
      }

      String cleanJson = responseText.trim();
      if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.replaceAll(RegExp(r'^```json\s*|```\s*$'), '');
      }

      final Map<String, dynamic> aiData = jsonDecode(cleanJson.trim());
      final String matchedId = aiData['matched_id'] ?? 'generated';
      _detectedName = aiData['name'] ?? 'Detected Model';

      if (matchedId != 'generated') {
        final db = await DatabaseHelper.instance.database;
        final List<Map<String, dynamic>> maps = await db.query(
          'origami_models',
          where: 'id = ?',
          whereArgs: [matchedId],
        );

        if (maps.isNotEmpty) {
          if (!mounted) return;
          setState(() {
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
            _isGeneratedModel = false;
            _isAnalyzing = false;
          });
          return;
        }
      }

      if (!mounted) return;
      setState(() {
        final generatedModelInstance = OrigamiModel(
          id: 'gen_${DateTime.now().millisecondsSinceEpoch}',
          name: _detectedName,
          category: aiData['category'] ?? 'Others',
          difficulty: aiData['difficulty'] ?? 'Easy',
          duration: int.tryParse(aiData['duration']?.toString() ?? '5') ?? 5,
          imageUrl: '[https://i.postimg.cc/SKvW4jcX/550px-nowatermark-Fold-an-Origami-Star-(Shuriken)-Step-17-Version-4.jpg](https://i.postimg.cc/SKvW4jcX/550px-nowatermark-Fold-an-Origami-Star-(Shuriken)-Step-17-Version-4.jpg)',
          paperSize: '15x15 cm',
        );

        _suggestions = [generatedModelInstance];
        _generatedSteps = aiData['steps'] ?? [];
        _isGeneratedModel = true;
        _isAnalyzing = false;
      });

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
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
          : _errorMessage.isNotEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error: $_errorMessage', style: const TextStyle(color: Colors.red)),
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  final String currentImageUrl = item.imageUrl ?? '';

                  return Card(
                    elevation: 3,
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: currentImageUrl.isNotEmpty
                            ? Image.network(
                          currentImageUrl,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.extension, color: Colors.orange),
                        )
                            : const Icon(Icons.extension, color: Colors.orange),
                      ),
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Category: ${item.category} • Difficulty: ${item.difficulty}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        if (_isGeneratedModel) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrigamiDetailScreen(
                                model: item,
                                generatedSteps: _generatedSteps,
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrigamiDetailScreen(
                                model: item,
                              ),
                            ),
                          );
                        }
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