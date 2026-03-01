import 'package:flutter_test/flutter_test.dart';
import 'package:aura_pal/services/friend_engine.dart';
import 'package:aura_pal/models/aura_archetype.dart';
import 'package:aura_pal/models/palm_reading.dart';

void main() {
  late FriendEngine engine;

  setUp(() {
    engine = FriendEngine();
  });

  group('FriendEngine.generateInviteCode', () {
    test('generates a 6-character code', () {
      final code = engine.generateInviteCode('test-user-id');
      expect(code.length, equals(6));
    });

    test('generates only valid characters', () {
      final code = engine.generateInviteCode('test-user-id');
      expect(RegExp(r'^[A-Z0-9]{6}$').hasMatch(code), isTrue);
    });

    test('is deterministic for the same userId', () {
      final code1 = engine.generateInviteCode('user-abc');
      final code2 = engine.generateInviteCode('user-abc');
      expect(code1, equals(code2));
    });

    test('generates different codes for different userIds', () {
      final code1 = engine.generateInviteCode('user-1');
      final code2 = engine.generateInviteCode('user-2');
      expect(code1, isNot(equals(code2)));
    });
  });

  group('FriendEngine.isValidInviteCode', () {
    test('accepts valid 6-char alphanumeric codes', () {
      expect(engine.isValidInviteCode('ABC123'), isTrue);
      expect(engine.isValidInviteCode('ZZZZZ9'), isTrue);
    });

    test('rejects too short', () {
      expect(engine.isValidInviteCode('ABC'), isFalse);
    });

    test('rejects too long', () {
      expect(engine.isValidInviteCode('ABCDEFG'), isFalse);
    });

    test('rejects lowercase (input is not uppercased)', () {
      expect(engine.isValidInviteCode('abc123'), isFalse);
    });

    test('rejects special characters', () {
      expect(engine.isValidInviteCode('ABC-12'), isFalse);
    });
  });

  group('FriendEngine.parseInviteCode', () {
    test('normalizes valid code', () {
      expect(engine.parseInviteCode('  abc123  '), equals('ABC123'));
    });

    test('strips non-alphanumeric characters', () {
      expect(engine.parseInviteCode('AB-C1-23'), equals('ABC123'));
    });

    test('returns null for invalid input', () {
      expect(engine.parseInviteCode('hi'), isNull);
      expect(engine.parseInviteCode(''), isNull);
    });
  });

  group('FriendEngine.computeCompatibility', () {
    test('same aura archetype gives high score', () {
      final score = engine.computeCompatibility(
        myAura: AuraArchetype.blue,
        friendAura: AuraArchetype.blue,
      );
      expect(score, greaterThanOrEqualTo(50));
    });

    test('complementary auras score highest', () {
      final complementary = engine.computeCompatibility(
        myAura: AuraArchetype.blue,
        friendAura: AuraArchetype.orange,
      );
      final same = engine.computeCompatibility(
        myAura: AuraArchetype.blue,
        friendAura: AuraArchetype.blue,
      );
      expect(complementary, greaterThan(same));
    });

    test('matching palm traits increases score', () {
      const traits = PalmTraits(
        heartLine: 'long_curved',
        headLine: 'curved',
        lifeLine: 'deep',
      );

      final withMatch = engine.computeCompatibility(
        myAura: AuraArchetype.blue,
        friendAura: AuraArchetype.green,
        myPalm: traits,
        friendPalm: traits,
      );

      final withoutMatch = engine.computeCompatibility(
        myAura: AuraArchetype.blue,
        friendAura: AuraArchetype.green,
        myPalm: traits,
        friendPalm: const PalmTraits(
          heartLine: 'short_straight',
          headLine: 'straight',
          lifeLine: 'light',
        ),
      );

      expect(withMatch, greaterThan(withoutMatch));
    });

    test('mood overlap increases score', () {
      final withOverlap = engine.computeCompatibility(
        myMoods: ['happy', 'calm', 'creative'],
        friendMoods: ['happy', 'calm', 'energetic'],
      );

      final withoutOverlap = engine.computeCompatibility(
        myMoods: ['happy', 'calm', 'creative'],
        friendMoods: ['excited', 'passionate', 'energetic'],
      );

      expect(withOverlap, greaterThan(withoutOverlap));
    });

    test('returns value between 0 and 100', () {
      final score = engine.computeCompatibility(
        myAura: AuraArchetype.red,
        friendAura: AuraArchetype.indigo,
        myPalm: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
        friendPalm: const PalmTraits(
          heartLine: 'short_straight',
          headLine: 'straight',
          lifeLine: 'light',
        ),
        myMoods: ['happy'],
        friendMoods: ['calm'],
      );
      expect(score, greaterThanOrEqualTo(0));
      expect(score, lessThanOrEqualTo(100));
    });
  });

  group('FriendEngine.generateCompatibilitySummary', () {
    test('high score returns positive summary', () {
      final summary = engine.generateCompatibilitySummary(80);
      expect(summary['greatFor'], isNotNull);
      expect(summary['watchOut'], isNotNull);
      expect(summary['tryThis'], isNotNull);
    });

    test('medium score returns balanced summary', () {
      final summary = engine.generateCompatibilitySummary(60);
      expect(summary['greatFor'], isNotNull);
    });

    test('low score returns growth-oriented summary', () {
      final summary = engine.generateCompatibilitySummary(30);
      expect(summary['greatFor'], isNotNull);
    });
  });
}
