import 'dart:math';
import '../models/models.dart';

/// Generates daily horoscopes deterministically using a seed
/// derived from userId + date. Works fully offline.
///
/// For entertainment and self-reflection only.
class HoroscopeEngine {
  /// Generate today's horoscope for a user.
  Horoscope generateDaily({
    required String userId,
    required String date, // YYYY-MM-DD
    AuraArchetype? auraArchetype,
    PalmTraits? palmTraits,
    String? zodiacSign,
  }) {
    final seed = _computeSeed(userId, date);
    final rng = Random(seed);

    final archetype = auraArchetype ?? AuraArchetype.values[rng.nextInt(7)];
    final themeIndex = rng.nextInt(_themes.length);
    final theme = _themes[themeIndex];

    final text = _buildHoroscopeText(
      rng: rng,
      archetype: archetype,
      palmTraits: palmTraits,
      zodiacSign: zodiacSign,
      theme: theme,
    );

    final luckyColor = _luckyColors[rng.nextInt(_luckyColors.length)];
    final doAdvice = _doAdvices[rng.nextInt(_doAdvices.length)];
    final dontAdvice = _dontAdvices[rng.nextInt(_dontAdvices.length)];

    return Horoscope(
      text: text,
      luckyColor: luckyColor,
      focusTheme: theme,
      doAdvice: doAdvice,
      dontAdvice: dontAdvice,
    );
  }

  /// Compute a deterministic seed from userId and date string.
  int _computeSeed(String userId, String date) {
    final combined = '$userId:$date';
    int hash = 0;
    for (int i = 0; i < combined.length; i++) {
      hash = ((hash << 5) - hash + combined.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    return hash;
  }

  /// Compute seed (exposed for testing).
  int computeSeedForTest(String userId, String date) =>
      _computeSeed(userId, date);

  String _buildHoroscopeText({
    required Random rng,
    required AuraArchetype archetype,
    PalmTraits? palmTraits,
    String? zodiacSign,
    required String theme,
  }) {
    final opening = _openings[rng.nextInt(_openings.length)];
    final archetypeAdvice = _archetypeAdvice[archetype]!;
    final advice = archetypeAdvice[rng.nextInt(archetypeAdvice.length)];

    String palmInsight = '';
    if (palmTraits != null) {
      palmInsight = _palmInsight(palmTraits, rng);
    }

    String zodiacInsight = '';
    if (zodiacSign != null && zodiacSign.isNotEmpty) {
      zodiacInsight =
          ' As a ${zodiacSign[0].toUpperCase()}${zodiacSign.substring(1)}, $theme '
          'resonates especially strongly with you today.';
    }

    final closing = _closings[rng.nextInt(_closings.length)];

    return '$opening $advice$palmInsight$zodiacInsight $closing';
  }

  String _palmInsight(PalmTraits traits, Random rng) {
    if (traits.headLine == 'curved') {
      return ' Your creative mind is especially active — trust those unconventional ideas.';
    } else {
      return ' Your analytical nature will help you cut through confusion today.';
    }
  }

  // -- Template libraries --

  static const _themes = [
    'Connection',
    'Growth',
    'Courage',
    'Balance',
    'Creativity',
    'Clarity',
    'Abundance',
    'Transformation',
    'Gratitude',
    'Adventure',
  ];

  static const _openings = [
    'Today brings a wave of fresh energy.',
    'The day ahead holds interesting possibilities.',
    'A subtle shift in energy surrounds you today.',
    'You may notice something different in the air today.',
    'Today invites you to look at things from a new angle.',
    'A quiet sense of purpose may guide you today.',
  ];

  static const _closings = [
    'Remember: you shape your day more than any stars do.',
    'Trust yourself — you have everything you need within.',
    'Take a moment to appreciate how far you\'ve come.',
    'Small kindnesses today will ripple further than you know.',
    'Whatever you choose, let it align with your truest self.',
    'This is for fun and reflection — your real power is in your choices.',
  ];

  static const _archetypeAdvice = {
    AuraArchetype.blue: [
      'Your thoughtful nature serves you well — a good day for honest conversations.',
      'Take time for quiet reflection; your best insights come in stillness.',
      'Your calm presence may be exactly what someone around you needs.',
    ],
    AuraArchetype.green: [
      'Nurture a project or relationship that needs your care today.',
      'Nature may hold a message for you — spend a moment outdoors if you can.',
      'Your healing presence is amplified; be generous but remember your own needs.',
    ],
    AuraArchetype.purple: [
      'Creative inspiration may strike at unexpected moments — keep a note handy.',
      'Your intuition is heightened; pay attention to gut feelings.',
      'A creative outlet will help you process the deep feelings moving through you.',
    ],
    AuraArchetype.yellow: [
      'Share your enthusiasm generously — it lifts everyone around you.',
      'Your curiosity leads you somewhere interesting today. Follow it.',
      'A cheerful approach to a challenge will unlock the solution.',
    ],
    AuraArchetype.orange: [
      'Express yourself boldly today; your creative voice matters.',
      'Social connections bring unexpected joy — reach out to someone.',
      'Your adventurous spirit is calling — try something new, even if small.',
    ],
    AuraArchetype.red: [
      'Channel your fierce energy into a goal that truly matters to you.',
      'Your determination is powerful today; use it with intention.',
      'Bold action is favored, but let courage come from love, not fear.',
    ],
    AuraArchetype.indigo: [
      'Trust the deeper pattern you\'re sensing beneath surface events.',
      'Your empathy is a gift today — but set clear emotional boundaries.',
      'Wisdom comes from integration; connect the dots between recent experiences.',
    ],
  };

  static const _luckyColors = [
    'Coral',
    'Teal',
    'Lavender',
    'Gold',
    'Sage',
    'Rose',
    'Sky Blue',
    'Amber',
    'Mint',
    'Peach',
  ];

  static const _doAdvices = [
    'Take 5 minutes for deep breathing',
    'Write down three things you appreciate',
    'Reach out to a friend you haven\'t talked to recently',
    'Try something you\'ve been curious about',
    'Spend a few minutes in nature',
    'Give someone a genuine compliment',
    'Move your body in a way that feels good',
    'Start that small project you\'ve been thinking about',
  ];

  static const _dontAdvices = [
    'Don\'t overthink a decision — trust your first instinct',
    'Don\'t skip lunch — nourish your body',
    'Don\'t let comparison steal your joy today',
    'Don\'t say yes to something your gut says no to',
    'Don\'t neglect your own needs to please others',
    'Don\'t rush through conversations — listen fully',
    'Don\'t let a small setback define the whole day',
    'Don\'t forget to hydrate — seriously',
  ];
}
