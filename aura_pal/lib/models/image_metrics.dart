class ImageMetrics {
  final double brightness;
  final double contrast;
  final double warmth;
  final int avgBackgroundR;
  final int avgBackgroundG;
  final int avgBackgroundB;

  const ImageMetrics({
    required this.brightness,
    required this.contrast,
    required this.warmth,
    required this.avgBackgroundR,
    required this.avgBackgroundG,
    required this.avgBackgroundB,
  });

  Map<String, dynamic> toJson() => {
        'brightness': brightness,
        'contrast': contrast,
        'warmth': warmth,
        'avgBackgroundR': avgBackgroundR,
        'avgBackgroundG': avgBackgroundG,
        'avgBackgroundB': avgBackgroundB,
      };

  factory ImageMetrics.fromJson(Map<String, dynamic> json) => ImageMetrics(
        brightness: (json['brightness'] as num).toDouble(),
        contrast: (json['contrast'] as num).toDouble(),
        warmth: (json['warmth'] as num).toDouble(),
        avgBackgroundR: json['avgBackgroundR'] as int,
        avgBackgroundG: json['avgBackgroundG'] as int,
        avgBackgroundB: json['avgBackgroundB'] as int,
      );

  @override
  String toString() =>
      'ImageMetrics(brightness: ${brightness.toStringAsFixed(2)}, '
      'contrast: ${contrast.toStringAsFixed(2)}, '
      'warmth: ${warmth.toStringAsFixed(2)})';
}
