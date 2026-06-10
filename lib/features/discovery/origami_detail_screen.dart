import 'package:flutter/material.dart';
import '../../models/origami_model.dart';
import 'tutorial_screen.dart';

class OrigamiDetailScreen extends StatelessWidget {
  final OrigamiModel model;

  OrigamiDetailScreen({required this.model});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(model.name),
        actions: [
          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {})
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- SỬA KHỐI HIỂN THỊ ẢNH BÌA CHI TIẾT TẠI ĐÂY ---
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.orange[50],
            ),
            child: model.imageUrl != null && model.imageUrl!.isNotEmpty
                ? Image.network(
              model.imageUrl!,
              fit: BoxFit.cover, // Phủ kín toàn bộ chiều ngang vùng banner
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
                      Text('Không thể tải ảnh bìa', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              },
            )
                : const Center(
              child: Icon(Icons.insert_photo, size: 80, color: Colors.orange),
            ),
          ),
          // --- KẾT THÚC KHỐI SỬA ẢNH ---

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(model.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Chip(label: Text('Difficulty: ${model.difficulty}')),
                    const SizedBox(width: 10),
                    Chip(label: Text('Time: ${model.duration} mins')),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Materials Required:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('• Paper Dimensions: ${model.paperSize}', style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Start folding', style: TextStyle(fontSize: 18, color: Colors.white)),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => TutorialScreen(modelId: model.id)));
              },
            ),
          )
        ],
      ),
    );
  }
}