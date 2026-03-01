import '../models/models.dart';

/// Deterministic engine that maps image metrics + mood + energy
/// to an AuraArchetype, energy score, interpretation, and journal prompts.
///
/// For entertainment and self-reflection only.
class AuraEngine {
  /// Determine the aura archetype from a composite score map.
  AuraArchetype mapToArchetype(Map<String, double> composite) {
    final brightness = composite['brightness'] ?? 0.5;
    final contrast = composite['contrast'] ?? 0.2;
    final warmth = composite['warmth'] ?? 0.0;
    final energy = composite['energy'] ?? 0.5;
    final moodWarmth = composite['moodWarmth'] ?? 0.5;
    final moodCalm = composite['moodCalm'] ?? 0.5;

    // Weighted scoring for each archetype
    final scores = <AuraArchetype, double>{};

    scores[AuraArchetype.red] =
        warmth * 2.0 + energy * 1.5 + moodWarmth * 1.0 - moodCalm * 0.5;
    scores[AuraArchetype.orange] =
        warmth * 1.5 + energy * 1.0 + moodWarmth * 1.5 + brightness * 0.5;
    scores[AuraArchetype.yellow] =
        brightness * 2.0 + energy * 1.0 + moodWarmth * 0.5 + contrast * 0.5;
    scores[AuraArchetype.green] =
        moodCalm * 2.0 + (1 - contrast) * 1.0 + brightness * 0.5;
    scores[AuraArchetype.blue] =
        moodCalm * 1.5 + (1 - warmth) * 1.5 + (1 - energy) * 0.5;
    scores[AuraArchetype.indigo] =
        (1 - warmth) * 1.0 + contrast * 1.5 + moodCalm * 1.0 + energy * 0.5;
    scores[AuraArchetype.purple] =
        contrast * 1.5 + (1 - brightness) * 1.0 + moodCalm * 0.5 + energy * 0.5;

    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.first.key;
  }

  /// Compute energy score (0-100) from composite values.
  int computeEnergyScore(Map<String, double> composite) {
    final brightness = composite['brightness'] ?? 0.5;
    final contrast = composite['contrast'] ?? 0.2;
    final energy = composite['energy'] ?? 0.5;
    final warmth = composite['warmth'] ?? 0.0;

    final raw = (energy * 40 + brightness * 25 + contrast * 20 + warmth.abs() * 15);
    return raw.round().clamp(0, 100);
  }

  /// Generate interpretation text for a given archetype and energy score.
  String generateInterpretation(AuraArchetype archetype, int energyScore) {
    final energyLevel =
        energyScore > 70 ? 'high' : (energyScore > 40 ? 'moderate' : 'gentle');

    return _interpretations[archetype]!.replaceAll('{energy}', energyLevel);
  }

  /// Generate two journal prompts for the archetype.
  List<String> generatePrompts(AuraArchetype archetype) {
    return _journalPrompts[archetype] ?? _defaultPrompts;
  }

  // -- Template data --

  static const _interpretations = {
    AuraArchetype.blue:
        'Your aura radiates a cool, thoughtful blue energy today. With {energy} energy levels, '
            'your analytical mind is especially active. This is a wonderful time for deep thinking, '
            'problem-solving, and honest communication. Trust your inner wisdom.',
    AuraArchetype.green:
        'A nurturing green aura surrounds you today. With {energy} energy flow, '
            'your natural healing presence is amplified. You may find yourself drawn to nature, '
            'growth, and helping others. Balance is your superpower right now.',
    AuraArchetype.purple:
        'Your aura pulses with mystical purple energy. At a {energy} intensity, '
            'your creative and intuitive channels are wide open. Pay attention to your dreams '
            'and sudden inspirations — they carry valuable insights.',
    AuraArchetype.yellow:
        'A bright, optimistic yellow aura shines from you today. With {energy} energy, '
            'your natural enthusiasm and intellectual curiosity are heightened. Share your '
            'ideas freely — your positive outlook is contagious.',
    AuraArchetype.orange:
        'Your aura glows with creative orange energy. At a {energy} level, '
            'your passion for self-expression and adventure is ignited. This is an excellent '
            'time for creative projects and meaningful social connections.',
    AuraArchetype.red:
        'A bold red aura blazes around you today. With {energy} energy intensity, '
            'your drive and determination are at their peak. Channel this powerful energy '
            'into action — you have the courage to tackle any challenge.',
    AuraArchetype.indigo:
        'Your aura resonates with deep indigo wisdom. At a {energy} frequency, '
            'your perception and empathy are extraordinarily strong. You may sense things '
            'others miss. Take time for reflection and trust your deeper knowing.',
  };

  static const _journalPrompts = {
    AuraArchetype.blue: [
      'What truth have you been avoiding that deserves your attention today?',
      'If your calm mind could solve one problem right now, what would it be?',
    ],
    AuraArchetype.green: [
      'What area of your life is ready for new growth?',
      'How can you nurture yourself as generously as you nurture others?',
    ],
    AuraArchetype.purple: [
      'What creative idea keeps tugging at your attention?',
      'Describe a recent dream or intuition — what might it be telling you?',
    ],
    AuraArchetype.yellow: [
      'What exciting possibility are you most curious about right now?',
      'How can you share your optimism with someone who needs it today?',
    ],
    AuraArchetype.orange: [
      'What creative project has been waiting for your attention?',
      'Describe the adventure (big or small) your soul is craving.',
    ],
    AuraArchetype.red: [
      'What bold action have you been putting off that you\'re ready to take?',
      'Where in your life do you need to set stronger boundaries?',
    ],
    AuraArchetype.indigo: [
      'What deeper pattern are you beginning to see in your life?',
      'If you trusted your intuition completely today, what would you do differently?',
    ],
  };

  static const _defaultPrompts = [
    'What are you most grateful for today?',
    'What intention do you want to set for the rest of your day?',
  ];
}
