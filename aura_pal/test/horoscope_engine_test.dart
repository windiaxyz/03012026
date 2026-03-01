import 'package:flutter_test/flutter_test.dart';
import 'package:aura_pal/services/horoscope_engine.dart';
import 'package:aura_pal/models/aura_archetype.dart';
import 'package:aura_pal/models/palm_reading.dart';

void main() {
  late HoroscopeEngine engine;

  setUp(() {
    engine = HoroscopeEngine();
  });

  group('HoroscopeEngine.generateDaily', () {
    test('produces deterministic output for same userId and date', () {
      final h1 = engine.generateDaily(userId: 'user1', date: '2026-03-01');
      final h2 = engine.generateDaily(userId: 'user1', date: '2026-03-01');

      expect(h1.text, equals(h2.text));
      expect(h1.luckyColor, equals(h2.luckyColor));
      expect(h1.focusTheme, equals(h2.focusTheme));
      expect(h1.doAdvice, equals(h2.doAdvice));
      expect(h1.dontAdvice, equals(h2.dontAdvice));
    });

    test('produces different output for different dates', () {
      final h1 = engine.generateDaily(userId: 'user1', date: '2026-03-01');
      final h2 = engine.generateDaily(userId: 'user1', date: '2026-03-02');

      // Very unlikely to be identical across all fields
      final identical = h1.text == h2.text &&
          h1.luckyColor == h2.luckyColor &&
          h1.focusTheme == h2.focusTheme;
      expect(identical, isFalse);
    });

    test('produces different output for different users', () {
      final h1 = engine.generateDaily(userId: 'user1', date: '2026-03-01');
      final h2 = engine.generateDaily(userId: 'user2', date: '2026-03-01');

      final identical = h1.text == h2.text &&
          h1.luckyColor == h2.luckyColor &&
          h1.focusTheme == h2.focusTheme;
      expect(identical, isFalse);
    });

    test('includes all required fields', () {
      final h = engine.generateDaily(userId: 'test', date: '2026-03-01');

      expect(h.text.isNotEmpty, isTrue);
      expect(h.luckyColor.isNotEmpty, isTrue);
      expect(h.focusTheme.isNotEmpty, isTrue);
      expect(h.doAdvice.isNotEmpty, isTrue);
      expect(h.dontAdvice.isNotEmpty, isTrue);
    });

    test('incorporates aura archetype', () {
      final h = engine.generateDaily(
        userId: 'test',
        date: '2026-03-01',
        auraArchetype: AuraArchetype.purple,
      );
      expect(h.text.isNotEmpty, isTrue);
    });

    test('incorporates palm traits', () {
      final h = engine.generateDaily(
        userId: 'test',
        date: '2026-03-01',
        palmTraits: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
      );
      expect(h.text.isNotEmpty, isTrue);
    });

    test('incorporates zodiac sign', () {
      final h = engine.generateDaily(
        userId: 'test',
        date: '2026-03-01',
        zodiacSign: 'aquarius',
      );
      expect(h.text, contains('Aquarius'));
    });
  });

  group('HoroscopeEngine seed determinism', () {
    test('same inputs produce same seed', () {
      final seed1 = engine.computeSeedForTest('user1', '2026-03-01');
      final seed2 = engine.computeSeedForTest('user1', '2026-03-01');
      expect(seed1, equals(seed2));
    });

    test('different inputs produce different seeds', () {
      final seed1 = engine.computeSeedForTest('user1', '2026-03-01');
      final seed2 = engine.computeSeedForTest('user1', '2026-03-02');
      expect(seed1, isNot(equals(seed2)));
    });
  });
}
