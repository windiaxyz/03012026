import 'image_metrics.dart';
import 'aura_archetype.dart';

class AuraReading {
  final String id;
  final DateTime dateTime;
  final AuraArchetype auraArchetype;
  final String hexColor;
  final ImageMetrics metrics;
  final int energyScore;
  final List<String> moodTags;
  final String interpretation;
  final List<String> prompts;

  const AuraReading({
    required this.id,
    required this.dateTime,
    required this.auraArchetype,
    required this.hexColor,
    required this.metrics,
    required this.energyScore,
    required this.moodTags,
    required this.interpretation,
    required this.prompts,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTime': dateTime.toIso8601String(),
        'auraArchetype': auraArchetype.name,
        'hexColor': hexColor,
        'metrics': metrics.toJson(),
        'energyScore': energyScore,
        'moodTags': moodTags,
        'interpretation': interpretation,
        'prompts': prompts,
      };

  factory AuraReading.fromJson(Map<String, dynamic> json) => AuraReading(
        id: json['id'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        auraArchetype: AuraArchetype.values.firstWhere(
          (a) => a.name == json['auraArchetype'],
          orElse: () => AuraArchetype.blue,
        ),
        hexColor: json['hexColor'] as String,
        metrics: ImageMetrics.fromJson(json['metrics'] as Map<String, dynamic>),
        energyScore: json['energyScore'] as int,
        moodTags: List<String>.from(json['moodTags'] as List),
        interpretation: json['interpretation'] as String,
        prompts: List<String>.from(json['prompts'] as List),
      );
}
