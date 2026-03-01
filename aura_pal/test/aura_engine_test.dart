import 'package:flutter_test/flutter_test.dart';
import 'package:aura_pal/services/aura_engine.dart';
import 'package:aura_pal/models/aura_archetype.dart';

void main() {
  late AuraEngine engine;

  setUp(() {
    engine = AuraEngine();
  });

  group('AuraEngine.mapToArchetype', () {
    test('high warmth and energy maps to Red', () {
      final composite = {
        'brightness': 0.5,
        'contrast': 0.3,
        'warmth': 0.9,
        'energy': 0.9,
        'moodWarmth': 0.8,
        'moodCalm': 0.1,
      };

      final archetype = engine.mapToArchetype(composite);
      expect(archetype, equals(AuraArchetype.red));
    });

    test('high calm and low warmth maps to Blue', () {
      final composite = {
        'brightness': 0.3,
        'contrast': 0.2,
        'warmth': -0.5,
        'energy': 0.2,
        'moodWarmth': 0.1,
        'moodCalm': 0.9,
      };

      final archetype = engine.mapToArchetype(composite);
      expect(archetype, equals(AuraArchetype.blue));
    });

    test('high brightness and energy maps to Yellow', () {
      final composite = {
        'brightness': 0.95,
        'contrast': 0.5,
        'warmth': 0.3,
        'energy': 0.8,
        'moodWarmth': 0.6,
        'moodCalm': 0.0,
      };

      final archetype = engine.mapToArchetype(composite);
      expect(archetype, equals(AuraArchetype.yellow));
    });

    test('high calm and low contrast maps to Green', () {
      final composite = {
        'brightness': 0.6,
        'contrast': 0.1,
        'warmth': 0.0,
        'energy': 0.3,
        'moodWarmth': 0.2,
        'moodCalm': 0.95,
      };

      final archetype = engine.mapToArchetype(composite);
      expect(archetype, equals(AuraArchetype.green));
    });

    test('default values produce a valid archetype', () {
      final archetype = engine.mapToArchetype({});
      expect(AuraArchetype.values, contains(archetype));
    });
  });

  group('AuraEngine.computeEnergyScore', () {
    test('high energy and brightness returns high score', () {
      final score = engine.computeEnergyScore({
        'brightness': 0.8,
        'contrast': 0.5,
        'warmth': 0.3,
        'energy': 0.9,
      });
      expect(score, greaterThan(60));
      expect(score, lessThanOrEqualTo(100));
    });

    test('low energy returns low score', () {
      final score = engine.computeEnergyScore({
        'brightness': 0.2,
        'contrast': 0.1,
        'warmth': 0.0,
        'energy': 0.1,
      });
      expect(score, lessThan(40));
      expect(score, greaterThanOrEqualTo(0));
    });

    test('returns value clamped between 0 and 100', () {
      final score = engine.computeEnergyScore({
        'brightness': 1.0,
        'contrast': 1.0,
        'warmth': 1.0,
        'energy': 1.0,
      });
      expect(score, lessThanOrEqualTo(100));
      expect(score, greaterThanOrEqualTo(0));
    });
  });

  group('AuraEngine.generateInterpretation', () {
    test('returns non-empty string for all archetypes', () {
      for (final archetype in AuraArchetype.values) {
        final text = engine.generateInterpretation(archetype, 50);
        expect(text.isNotEmpty, isTrue,
            reason: 'Empty interpretation for ${archetype.name}');
        expect(text, contains('moderate'),
            reason: 'Energy level not interpolated for ${archetype.name}');
      }
    });

    test('high energy uses "high" in text', () {
      final text = engine.generateInterpretation(AuraArchetype.blue, 80);
      expect(text, contains('high'));
    });

    test('low energy uses "gentle" in text', () {
      final text = engine.generateInterpretation(AuraArchetype.blue, 20);
      expect(text, contains('gentle'));
    });
  });

  group('AuraEngine.generatePrompts', () {
    test('returns exactly 2 prompts for each archetype', () {
      for (final archetype in AuraArchetype.values) {
        final prompts = engine.generatePrompts(archetype);
        expect(prompts.length, equals(2),
            reason: 'Wrong prompt count for ${archetype.name}');
        for (final p in prompts) {
          expect(p.isNotEmpty, isTrue);
        }
      }
    });
  });
}
