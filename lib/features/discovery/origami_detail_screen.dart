import 'package:flutter/material.dart';
import '../../models/origami_model.dart';
import '../../core/database/database_helper.dart';
import 'tutorial_screen.dart';

class OrigamiDetailScreen extends StatefulWidget {
  final OrigamiModel model;
  final List<dynamic>? generatedSteps;

  const OrigamiDetailScreen({
    super.key,
    required this.model,
    this.generatedSteps,
  });

  @override
  State<OrigamiDetailScreen> createState() => _OrigamiDetailScreenState();
}

class _OrigamiDetailScreenState extends State<OrigamiDetailScreen> {
  bool _isFavorite = false;
  final String _currentUserId = "u_admin";

  @override
  void initState() {
    super.initState();
    if (!widget.model.id.startsWith('gen_')) {
      _checkFavoriteStatus();
    }
  }

  void _checkFavoriteStatus() async {
    bool fav = await DatabaseHelper.instance.isFavorite(_currentUserId, widget.model.id);
    if (mounted) {
      setState(() {
        _isFavorite = fav;
      });
    }
  }

  void _toggleFavorite() async {
    if (widget.model.id.startsWith('gen_')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI-generated models cannot be added to favorites yet!'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    bool newStatus = await DatabaseHelper.instance.toggleFavorite(_currentUserId, widget.model.id);
    if (!mounted) return;
    setState(() {
      _isFavorite = newStatus;
    });

    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newStatus ? 'Added to favorites!' : 'Removed from favorites!'),
        duration: const Duration(seconds: 1),
        backgroundColor: newStatus ? Colors.green : Colors.grey[700],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAiGenerated = widget.model.id.startsWith('gen_');
    final String currentImageUrl = widget.model.imageUrl ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.model.name),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.orange[50],
            ),
            child: currentImageUrl.isNotEmpty
                ? Image.network(
              currentImageUrl,
              fit: BoxFit.cover,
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
                      Text('Unable to load cover image', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              },
            )
                : const Center(
              child: Icon(Icons.insert_photo, size: 80, color: Colors.orange),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.model.name,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (isAiGenerated)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'AI Smart Result',
                          style: TextStyle(color: Colors.green[800], fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Chip(label: Text('Difficulty: ${widget.model.difficulty}')),
                    const SizedBox(width: 10),
                    Chip(label: Text('Time: ${widget.model.duration} mins')),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Materials Required:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('• Paper Dimensions: ${widget.model.paperSize}', style: const TextStyle(fontSize: 16)),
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
                if (isAiGenerated && widget.generatedSteps != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text('${widget.model.name} Tutorial')),
                        body: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: widget.generatedSteps!.length,
                          itemBuilder: (ctx, idx) {
                            final step = widget.generatedSteps![idx];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Step ${step['step_number'] ?? (idx + 1)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orange),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      step['caption'] ?? '',
                                      style: const TextStyle(fontSize: 15, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TutorialScreen(modelId: widget.model.id),
                    ),
                  );
                }
              },
            ),
          )
        ],
      ),
    );
  }
}