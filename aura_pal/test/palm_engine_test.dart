import 'package:flutter_test/flutter_test.dart';
import 'package:aura_pal/services/palm_engine.dart';
import 'package:aura_pal/models/palm_reading.dart';
import 'package:aura_pal/models/image_metrics.dart';

void main() {
  late PalmEngine engine;

  setUp(() {
    engine = PalmEngine();
  });

  group('PalmEngine.generateReading', () {
    test('generates a valid PalmReading', () {
      final reading = engine.generateReading(
        id: 'test-id',
        traits: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
        qualityScore: 0.8,
      );

      expect(reading.id, equals('test-id'));
      expect(reading.traits.heartLine, equals('long_curved'));
      expect(reading.traits.headLine, equals('curved'));
      expect(reading.traits.lifeLine, equals('deep'));
      expect(reading.qualityScore, equals(0.8));
      expect(reading.interpretation.isNotEmpty, isTrue);
      expect(reading.traitCards.length, equals(3));
    });

    test('interpretation mentions emotional nature', () {
      final reading = engine.generateReading(
        id: 'test',
        traits: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
        qualityScore: 0.75,
      );

      expect(reading.interpretation, contains('expressive'));
      expect(reading.interpretation, contains('creative'));
      expect(reading.interpretation, contains('resilient'));
    });

    test('short heart line produces reserved interpretation', () {
      final reading = engine.generateReading(
        id: 'test',
        traits: const PalmTraits(
          heartLine: 'short_straight',
          headLine: 'straight',
          lifeLine: 'light',
        ),
        qualityScore: 0.6,
      );

      expect(reading.interpretation, contains('reserved'));
      expect(reading.interpretation, contains('analytical'));
      expect(reading.interpretation, contains('adaptable'));
    });

    test('includes entertainment disclaimer', () {
      final reading = engine.generateReading(
        id: 'test',
        traits: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
        qualityScore: 0.75,
      );

      expect(reading.interpretation, contains('entertainment'));
    });

    test('trait cards contain Heart, Mind, and Vitality', () {
      final reading = engine.generateReading(
        id: 'test',
        traits: const PalmTraits(
          heartLine: 'long_curved',
          headLine: 'curved',
          lifeLine: 'deep',
        ),
        qualityScore: 0.75,
      );

      expect(reading.traitCards[0], startsWith('Heart:'));
      expect(reading.traitCards[1], startsWith('Mind:'));
      expect(reading.traitCards[2], startsWith('Vitality:'));
    });
  });

  group('PalmEngine.computeQuality', () {
    test('higher contrast gives higher quality', () {
      final highContrast = engine.computeQuality(const ImageMetrics(
        brightness: 0.5,
        contrast: 0.45,
        warmth: 0.0,
        avgBackgroundR: 128,
        avgBackgroundG: 128,
        avgBackgroundB: 128,
      ));

      final lowContrast = engine.computeQuality(const ImageMetrics(
        brightness: 0.5,
        contrast: 0.05,
        warmth: 0.0,
        avgBackgroundR: 128,
        avgBackgroundG: 128,
        avgBackgroundB: 128,
      ));

      expect(highContrast, greaterThan(lowContrast));
    });

    test('returns value between 0 and 1', () {
      final quality = engine.computeQuality(const ImageMetrics(
        brightness: 0.7,
        contrast: 0.3,
        warmth: 0.1,
        avgBackgroundR: 150,
        avgBackgroundG: 140,
        avgBackgroundB: 130,
      ));

      expect(quality, greaterThanOrEqualTo(0.0));
      expect(quality, lessThanOrEqualTo(1.0));
    });
  });

  group('PalmEngine options', () {
    test('heartLineOptions has 4 options', () {
      expect(PalmEngine.heartLineOptions.length, equals(4));
    });

    test('headLineOptions has 2 options', () {
      expect(PalmEngine.headLineOptions.length, equals(2));
    });

    test('lifeLineOptions has 2 options', () {
      expect(PalmEngine.lifeLineOptions.length, equals(2));
    });
  });
}
