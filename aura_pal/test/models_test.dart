import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:aura_pal/models/models.dart';

void main() {
  group('AuraReading serialization', () {
    test('roundtrips through JSON', () {
      final reading = AuraReading(
        id: 'test-id',
        dateTime: DateTime(2026, 3, 1, 12, 0),
        auraArchetype: AuraArchetype.purple,
        hexColor: '#9C27B0',
        metrics: const ImageMetrics(
          brightness: 0.6,
          contrast: 0.3,
          warmth: 0.1,
          avgBackgroundR: 150,
          avgBackgroundG: 140,
          avgBackgroundB: 170,
        ),
        energyScore: 72,
        moodTags: ['calm', 'creative'],
        interpretation: 'Test interpretation',
        prompts: ['Prompt 1', 'Prompt 2'],
      );

      final json = reading.toJson();
      final restored = AuraReading.fromJson(json);

      expect(restored.id, equals(reading.id));
      expect(restored.auraArchetype, equals(reading.auraArchetype));
      expect(restored.hexColor, equals(reading.hexColor));
      expect(restored.energyScore, equals(reading.energyScore));
      expect(restored.moodTags, equals(reading.moodTags));
      expect(restored.interpretation, equals(reading.interpretation));
      expect(restored.prompts, equals(reading.prompts));
    });

    test('serializes to valid JSON string', () {
      final reading = AuraReading(
        id: 'id',
        dateTime: DateTime(2026, 1, 1),
        auraArchetype: AuraArchetype.blue,
        hexColor: '#4A90D9',
        metrics: const ImageMetrics(
          brightness: 0.5,
          contrast: 0.2,
          warmth: 0.0,
          avgBackgroundR: 128,
          avgBackgroundG: 128,
          avgBackgroundB: 128,
        ),
        energyScore: 50,
        moodTags: [],
        interpretation: 'Test',
        prompts: [],
      );

      final jsonStr = jsonEncode(reading.toJson());
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['id'], equals('id'));
    });
  });

  group('PalmReading serialization', () {
    test('roundtrips through JSON', () {
      final reading = PalmReading(
        id: 'palm-1',
        dateTime: DateTime(2026, 3, 1),
        traits: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
        qualityScore: 0.78,
        interpretation: 'Palm test',
        traitCards: ['Heart: test', 'Mind: test', 'Vitality: test'],
      );

      final json = reading.toJson();
      final restored = PalmReading.fromJson(json);

      expect(restored.id, equals(reading.id));
      expect(restored.traits.heartLine, equals('long_curved'));
      expect(restored.traits.headLine, equals('curved'));
      expect(restored.traits.lifeLine, equals('deep'));
      expect(restored.qualityScore, equals(0.78));
    });
  });

  group('DailyProfile serialization', () {
    test('roundtrips with horoscope', () {
      final profile = DailyProfile(
        date: '2026-03-01',
        auraReadingId: 'aura-1',
        palmReadingId: 'palm-1',
        horoscope: const Horoscope(
          text: 'Test horoscope',
          luckyColor: 'Coral',
          focusTheme: 'Growth',
          doAdvice: 'Do something',
          dontAdvice: 'Don\'t worry',
        ),
      );

      final json = profile.toJson();
      final restored = DailyProfile.fromJson(json);

      expect(restored.date, equals(profile.date));
      expect(restored.auraReadingId, equals('aura-1'));
      expect(restored.palmReadingId, equals('palm-1'));
      expect(restored.horoscope!.text, equals('Test horoscope'));
      expect(restored.horoscope!.luckyColor, equals('Coral'));
    });

    test('roundtrips without horoscope', () {
      const profile = DailyProfile(date: '2026-03-01');
      final json = profile.toJson();
      final restored = DailyProfile.fromJson(json);
      expect(restored.horoscope, isNull);
    });
  });

  group('UserProfile', () {
    test('copyWith preserves unchanged fields', () {
      const user = UserProfile(
        userId: 'u1',
        displayName: 'Test',
        zodiacSign: 'pisces',
        shareEnabled: true,
        inviteCode: 'ABC123',
      );

      final updated = user.copyWith(displayName: 'Updated');
      expect(updated.userId, equals('u1'));
      expect(updated.displayName, equals('Updated'));
      expect(updated.zodiacSign, equals('pisces'));
      expect(updated.shareEnabled, isTrue);
    });
  });

  group('FriendProfile serialization', () {
    test('roundtrips through JSON', () {
      const friend = FriendProfile(
        friendId: 'f1',
        displayName: 'Luna',
        zodiacSign: 'pisces',
        latestSharedSummary: FriendSharedSummary(
          auraArchetypeName: 'purple',
          auraHexColor: '#9C27B0',
          energyScore: 68,
        ),
        compatibilityScore: 82,
      );

      final json = friend.toJson();
      final restored = FriendProfile.fromJson(json);

      expect(restored.friendId, equals('f1'));
      expect(restored.displayName, equals('Luna'));
      expect(restored.latestSharedSummary!.auraArchetypeName, equals('purple'));
      expect(restored.compatibilityScore, equals(82));
    });
  });

  group('PalmTraits equality', () {
    test('equal traits are equal', () {
      const a = PalmTraits(
        heartLine: 'long_curved',
        headLine: 'curved',
        lifeLine: 'deep',
      );
      const b = PalmTraits(
        heartLine: 'long_curved',
        headLine: 'curved',
        lifeLine: 'deep',
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('different traits are not equal', () {
      const a = PalmTraits(
        heartLine: 'long_curved',
        headLine: 'curved',
        lifeLine: 'deep',
      );
      const b = PalmTraits(
        heartLine: 'short_straight',
        headLine: 'straight',
        lifeLine: 'light',
      );
      expect(a, isNot(equals(b)));
    });
  });
}
