class TutorialStep {
  final String id;
  final String modelId;
  final int stepNumber;
  final String mediaUrl;
  final String caption;

  TutorialStep({
    required this.id,
    required this.modelId,
    required this.stepNumber,
    required this.mediaUrl,
    required this.caption,
  });

  factory TutorialStep.fromMap(Map<String, dynamic> map) {
    return TutorialStep(
      id: map['id'] ?? '',
      modelId: map['model_id'] ?? '',
      stepNumber: map['step_number'] ?? 0,
      mediaUrl: map['media_url'] ?? '',
      caption: map['caption'] ?? '',
    );
  }
}