class PalmTraits {
  final String heartLine; // 'short_straight', 'short_curved', 'long_straight', 'long_curved'
  final String headLine; // 'straight', 'curved'
  final String lifeLine; // 'deep', 'light'

  const PalmTraits({
    required this.heartLine,
    required this.headLine,
    required this.lifeLine,
  });

  Map<String, dynamic> toJson() => {
        'heartLine': heartLine,
        'headLine': headLine,
        'lifeLine': lifeLine,
      };

  factory PalmTraits.fromJson(Map<String, dynamic> json) => PalmTraits(
        heartLine: json['heartLine'] as String,
        headLine: json['headLine'] as String,
        lifeLine: json['lifeLine'] as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PalmTraits &&
          heartLine == other.heartLine &&
          headLine == other.headLine &&
          lifeLine == other.lifeLine;

  @override
  int get hashCode => Object.hash(heartLine, headLine, lifeLine);
}

class PalmReading {
  final String id;
  final DateTime dateTime;
  final PalmTraits traits;
  final double qualityScore;
  final String interpretation;
  final List<String> traitCards;

  const PalmReading({
    required this.id,
    required this.dateTime,
    required this.traits,
    required this.qualityScore,
    required this.interpretation,
    required this.traitCards,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTime': dateTime.toIso8601String(),
        'traits': traits.toJson(),
        'qualityScore': qualityScore,
        'interpretation': interpretation,
        'traitCards': traitCards,
      };

  factory PalmReading.fromJson(Map<String, dynamic> json) => PalmReading(
        id: json['id'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        traits: PalmTraits.fromJson(json['traits'] as Map<String, dynamic>),
        qualityScore: (json['qualityScore'] as num).toDouble(),
        interpretation: json['interpretation'] as String,
        traitCards: List<String>.from(json['traitCards'] as List),
      );
}
