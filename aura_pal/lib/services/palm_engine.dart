import '../models/models.dart';

/// Engine for generating palm reading interpretations from guided Q&A answers.
///
/// For entertainment and self-reflection only.
class PalmEngine {
  /// Generate a full PalmReading from user-selected traits and a quality score.
  PalmReading generateReading({
    required String id,
    required PalmTraits traits,
    required double qualityScore,
  }) {
    final traitCards = _buildTraitCards(traits);
    final interpretation = _buildInterpretation(traits);

    return PalmReading(
      id: id,
      dateTime: DateTime.now(),
      traits: traits,
      qualityScore: qualityScore,
      interpretation: interpretation,
      traitCards: traitCards,
    );
  }

  /// Build descriptive trait cards from palm traits.
  List<String> _buildTraitCards(PalmTraits traits) {
    return [
      _heartLineCard(traits.heartLine),
      _headLineCard(traits.headLine),
      _lifeLineCard(traits.lifeLine),
    ];
  }

  String _heartLineCard(String heartLine) {
    switch (heartLine) {
      case 'long_curved':
        return 'Heart: You express emotions freely and warmly. '
            'Your open-hearted nature draws people to you.';
      case 'long_straight':
        return 'Heart: You feel deeply but express love through actions rather than words. '
            'Your loyalty runs deep.';
      case 'short_curved':
        return 'Heart: You are selective about who you open up to, '
            'but those you let in experience genuine warmth.';
      case 'short_straight':
        return 'Heart: You value independence in relationships. '
            'Your love is steady and practical.';
      default:
        return 'Heart: Your emotional landscape is uniquely yours to explore.';
    }
  }

  String _headLineCard(String headLine) {
    switch (headLine) {
      case 'straight':
        return 'Mind: You think clearly and logically. '
            'Your practical approach helps you solve problems efficiently.';
      case 'curved':
        return 'Mind: You think creatively and imaginatively. '
            'Your intuitive approach reveals solutions others might miss.';
      default:
        return 'Mind: Your thinking style is uniquely balanced.';
    }
  }

  String _lifeLineCard(String lifeLine) {
    switch (lifeLine) {
      case 'deep':
        return 'Vitality: You possess strong inner resilience. '
            'Your energy reserves run deep, supporting you through challenges.';
      case 'light':
        return 'Vitality: You are sensitive to your environment. '
            'Your adaptability is a strength — you flow where rigid energy would break.';
      default:
        return 'Vitality: Your life force is uniquely expressed.';
    }
  }

  String _buildInterpretation(PalmTraits traits) {
    final heart = traits.heartLine.contains('long') ? 'expressive' : 'reserved';
    final heartStyle =
        traits.heartLine.contains('curved') ? 'intuitive' : 'practical';
    final mind = traits.headLine == 'curved' ? 'creative' : 'analytical';
    final vitality = traits.lifeLine == 'deep' ? 'resilient' : 'adaptable';

    return 'Your palm suggests a $heart and $heartStyle emotional nature, '
        'combined with a $mind thinking style. '
        'Your vitality pattern indicates you are naturally $vitality. '
        'Together, these traits create a unique personal signature. '
        'Remember: these reflections are for entertainment and self-discovery — '
        'your choices shape your path far more than any line on your hand.';
  }

  /// Compute a simple quality heuristic from image contrast.
  /// Returns 0.0 to 1.0.
  double computeQuality(ImageMetrics metrics) {
    // Higher contrast + moderate brightness = clearer palm photo
    final contrastScore = metrics.contrast.clamp(0.0, 0.5) * 2;
    final brightnessScore = 1.0 - (metrics.brightness - 0.5).abs() * 2;
    return ((contrastScore * 0.6 + brightnessScore * 0.4) * 100).roundToDouble() / 100;
  }

  /// Get all valid heart line options.
  static const heartLineOptions = [
    ('short_straight', 'Short & Straight'),
    ('short_curved', 'Short & Curved'),
    ('long_straight', 'Long & Straight'),
    ('long_curved', 'Long & Curved'),
  ];

  /// Get all valid head line options.
  static const headLineOptions = [
    ('straight', 'Straight'),
    ('curved', 'Curved'),
  ];

  /// Get all valid life line options.
  static const lifeLineOptions = [
    ('deep', 'Deep & Clear'),
    ('light', 'Light & Gentle'),
  ];
}
