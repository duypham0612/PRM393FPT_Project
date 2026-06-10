class OrigamiModel {
  final String id;
  final String name;
  final String category;
  final String difficulty;
  final int duration;
  final String imageUrl;
  final String paperSize;

  OrigamiModel({
    required this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.duration,
    required this.imageUrl,
    required this.paperSize,
  });

  factory OrigamiModel.fromMap(Map<String, dynamic> map) {
    return OrigamiModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      difficulty: map['difficulty'] ?? '',
      duration: map['duration'] ?? 0,
      imageUrl: map['image_url'] ?? '',
      paperSize: map['paper_size'] ?? '',
    );
  }
}