import 'package:uuid/uuid.dart';
import '../models/models.dart';

/// Provides fake/demo data for quick testing without camera.
class DemoService {
  static const _uuid = Uuid();

  static AuraReading generateFakeAuraReading({
    AuraArchetype? archetype,
    List<String>? moodTags,
    int? energyScore,
  }) {
    final arch = archetype ?? AuraArchetype.purple;
    final energy = energyScore ?? 72;

    return AuraReading(
      id: _uuid.v4(),
      dateTime: DateTime.now(),
      auraArchetype: arch,
      hexColor: arch.hexColor,
      metrics: const ImageMetrics(
        brightness: 0.62,
        contrast: 0.28,
        warmth: 0.15,
        avgBackgroundR: 180,
        avgBackgroundG: 160,
        avgBackgroundB: 200,
      ),
      energyScore: energy,
      moodTags: moodTags ?? ['calm', 'reflective', 'creative'],
      interpretation:
          'Your aura shimmers with ${arch.label.toLowerCase()} energy today, '
          'suggesting a ${arch.shortDescription.toLowerCase()} state of being. '
          'With an energy score of $energy, you\'re well-positioned for '
          'meaningful self-reflection. Remember: this is for entertainment only.',
      prompts: [
        'What creative idea has been quietly calling your attention?',
        'How can you honor your need for both solitude and connection today?',
      ],
    );
  }

  static PalmReading generateFakePalmReading() {
    return PalmReading(
      id: _uuid.v4(),
      dateTime: DateTime.now(),
      traits: const PalmTraits(
        heartLine: 'long_curved',
        headLine: 'curved',
        lifeLine: 'deep',
      ),
      qualityScore: 0.78,
      interpretation:
          'Your palm suggests an expressive and intuitive emotional nature, '
          'combined with a creative thinking style. Your vitality pattern '
          'indicates you are naturally resilient. Remember: this is for '
          'entertainment and self-reflection only.',
      traitCards: [
        'Heart: You express emotions freely and warmly.',
        'Mind: You think creatively and imaginatively.',
        'Vitality: You possess strong inner resilience.',
      ],
    );
  }

  static List<FriendProfile> generateMockFriends() {
    return [
      FriendProfile(
        friendId: _uuid.v4(),
        displayName: 'Luna Starweaver',
        zodiacSign: 'pisces',
        latestSharedSummary: const FriendSharedSummary(
          auraArchetypeName: 'purple',
          auraHexColor: '#9C27B0',
          energyScore: 68,
          horoscopeSnippet: 'Creative inspiration strikes today — stay open.',
          lastReadingDate: '2026-03-01',
        ),
        compatibilityScore: 82,
      ),
      FriendProfile(
        friendId: _uuid.v4(),
        displayName: 'Kai Sunchaser',
        zodiacSign: 'leo',
        latestSharedSummary: const FriendSharedSummary(
          auraArchetypeName: 'yellow',
          auraHexColor: '#FFEB3B',
          energyScore: 91,
          horoscopeSnippet: 'Your enthusiasm lights up every room today.',
          lastReadingDate: '2026-03-01',
        ),
        compatibilityScore: 65,
      ),
      FriendProfile(
        friendId: _uuid.v4(),
        displayName: 'River Moonstone',
        zodiacSign: 'cancer',
        latestSharedSummary: const FriendSharedSummary(
          auraArchetypeName: 'green',
          auraHexColor: '#4CAF50',
          energyScore: 55,
          horoscopeSnippet: 'Nurture what matters most — starting with yourself.',
          lastReadingDate: '2026-02-28',
        ),
        compatibilityScore: 74,
      ),
    ];
  }

  static UserProfile generateDemoUser() {
    final id = _uuid.v4();
    return UserProfile(
      userId: id,
      displayName: 'Aura Explorer',
      zodiacSign: 'aquarius',
      shareEnabled: true,
      inviteCode: 'DEMO42',
    );
  }
}
