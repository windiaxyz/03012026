import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:aura_pal/services/image_metrics_service.dart';

void main() {
  late ImageMetricsService service;

  setUp(() {
    service = ImageMetricsService();
  });

  group('ImageMetricsService.computeFromImage', () {
    test('white image has high brightness', () {
      final image = img.Image(width: 10, height: 10);
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          image.setPixelRgb(x, y, 255, 255, 255);
        }
      }

      final metrics = service.computeFromImage(image);
      expect(metrics.brightness, greaterThan(0.9));
    });

    test('black image has low brightness', () {
      final image = img.Image(width: 10, height: 10);
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          image.setPixelRgb(x, y, 0, 0, 0);
        }
      }

      final metrics = service.computeFromImage(image);
      expect(metrics.brightness, lessThan(0.1));
    });

    test('red image has positive warmth', () {
      final image = img.Image(width: 10, height: 10);
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          image.setPixelRgb(x, y, 255, 0, 0);
        }
      }

      final metrics = service.computeFromImage(image);
      expect(metrics.warmth, greaterThan(0.0));
    });

    test('blue image has negative warmth', () {
      final image = img.Image(width: 10, height: 10);
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          image.setPixelRgb(x, y, 0, 0, 255);
        }
      }

      final metrics = service.computeFromImage(image);
      expect(metrics.warmth, lessThan(0.0));
    });

    test('uniform image has low contrast', () {
      final image = img.Image(width: 10, height: 10);
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          image.setPixelRgb(x, y, 128, 128, 128);
        }
      }

      final metrics = service.computeFromImage(image);
      expect(metrics.contrast, lessThan(0.05));
    });

    test('checkerboard has higher contrast', () {
      final image = img.Image(width: 10, height: 10);
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          final isWhite = (x + y) % 2 == 0;
          image.setPixelRgb(
              x, y, isWhite ? 255 : 0, isWhite ? 255 : 0, isWhite ? 255 : 0);
        }
      }

      final metrics = service.computeFromImage(image);
      expect(metrics.contrast, greaterThan(0.3));
    });
  });

  group('ImageMetricsService.computeComposite', () {
    test('returns all expected keys', () {
      final metrics = service.computeFromImage(
        img.Image(width: 10, height: 10),
      );

      final composite = service.computeComposite(
        metrics: metrics,
        moodTags: ['happy', 'calm'],
        energySlider: 75,
      );

      expect(composite.containsKey('brightness'), isTrue);
      expect(composite.containsKey('contrast'), isTrue);
      expect(composite.containsKey('warmth'), isTrue);
      expect(composite.containsKey('energy'), isTrue);
      expect(composite.containsKey('moodWarmth'), isTrue);
      expect(composite.containsKey('moodCalm'), isTrue);
    });

    test('energy maps slider value correctly', () {
      final metrics = service.computeFromImage(
        img.Image(width: 10, height: 10),
      );

      final composite = service.computeComposite(
        metrics: metrics,
        moodTags: [],
        energySlider: 50,
      );

      expect(composite['energy'], equals(0.5));
    });

    test('warm moods increase moodWarmth', () {
      final metrics = service.computeFromImage(
        img.Image(width: 10, height: 10),
      );

      final warmComposite = service.computeComposite(
        metrics: metrics,
        moodTags: ['excited', 'happy', 'passionate'],
        energySlider: 50,
      );

      final calmComposite = service.computeComposite(
        metrics: metrics,
        moodTags: ['calm', 'peaceful', 'reflective'],
        energySlider: 50,
      );

      expect(warmComposite['moodWarmth']!, greaterThan(calmComposite['moodWarmth']!));
    });
  });
}
