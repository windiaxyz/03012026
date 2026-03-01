import 'dart:math';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../models/image_metrics.dart';

/// Pure functions for computing image metrics on-device.
/// No images are uploaded or stored — only derived numeric values are kept.
class ImageMetricsService {
  /// Compute metrics from raw image bytes (JPEG/PNG).
  ImageMetrics computeFromBytes(Uint8List bytes) {
    final image = img.decodeImage(bytes);
    if (image == null) {
      return _defaultMetrics();
    }
    return computeFromImage(image);
  }

  /// Compute metrics from a decoded image.
  ImageMetrics computeFromImage(img.Image image) {
    final edgePixels = _sampleEdgePixels(image);
    final allPixels = _sampleAllPixels(image, step: 4);

    final bgColor = _averageColor(edgePixels);
    final lumaValues = allPixels.map(_luma).toList();

    final brightness = lumaValues.isEmpty
        ? 0.5
        : lumaValues.reduce((a, b) => a + b) / lumaValues.length;

    final contrast = lumaValues.isEmpty ? 0.0 : _standardDeviation(lumaValues);

    final warmth = _computeWarmth(allPixels);

    return ImageMetrics(
      brightness: brightness.clamp(0.0, 1.0),
      contrast: contrast.clamp(0.0, 1.0),
      warmth: warmth.clamp(-1.0, 1.0),
      avgBackgroundR: bgColor[0],
      avgBackgroundG: bgColor[1],
      avgBackgroundB: bgColor[2],
    );
  }

  /// Map metrics + mood + energy into a composite score map for the AuraEngine.
  Map<String, double> computeComposite({
    required ImageMetrics metrics,
    required List<String> moodTags,
    required int energySlider,
  }) {
    return {
      'brightness': metrics.brightness,
      'contrast': metrics.contrast,
      'warmth': metrics.warmth,
      'energy': energySlider / 100.0,
      'moodWarmth': _moodWarmth(moodTags),
      'moodCalm': _moodCalm(moodTags),
    };
  }

  // -- Private helpers --

  List<List<int>> _sampleEdgePixels(img.Image image) {
    final pixels = <List<int>>[];
    final w = image.width;
    final h = image.height;
    final step = max(1, min(w, h) ~/ 30);

    for (int x = 0; x < w; x += step) {
      pixels.add(_pixelAt(image, x, 0));
      pixels.add(_pixelAt(image, x, h - 1));
    }
    for (int y = 0; y < h; y += step) {
      pixels.add(_pixelAt(image, 0, y));
      pixels.add(_pixelAt(image, w - 1, y));
    }
    return pixels;
  }

  List<List<int>> _sampleAllPixels(img.Image image, {int step = 4}) {
    final pixels = <List<int>>[];
    for (int y = 0; y < image.height; y += step) {
      for (int x = 0; x < image.width; x += step) {
        pixels.add(_pixelAt(image, x, y));
      }
    }
    return pixels;
  }

  List<int> _pixelAt(img.Image image, int x, int y) {
    final pixel = image.getPixel(x, y);
    return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt()];
  }

  List<int> _averageColor(List<List<int>> pixels) {
    if (pixels.isEmpty) return [128, 128, 128];
    int r = 0, g = 0, b = 0;
    for (final p in pixels) {
      r += p[0];
      g += p[1];
      b += p[2];
    }
    final n = pixels.length;
    return [r ~/ n, g ~/ n, b ~/ n];
  }

  double _luma(List<int> rgb) {
    return (0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]) / 255.0;
  }

  double _standardDeviation(List<double> values) {
    if (values.length < 2) return 0.0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance =
        values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) /
            values.length;
    return sqrt(variance);
  }

  double _computeWarmth(List<List<int>> pixels) {
    if (pixels.isEmpty) return 0.0;
    double totalWarmth = 0;
    for (final p in pixels) {
      totalWarmth += (p[0] - p[2]) / 255.0;
    }
    return totalWarmth / pixels.length;
  }

  static const _warmMoods = ['excited', 'happy', 'passionate', 'energetic', 'confident'];
  static const _calmMoods = ['calm', 'peaceful', 'reflective', 'relaxed', 'meditative'];

  double _moodWarmth(List<String> moods) {
    int score = 0;
    for (final m in moods) {
      if (_warmMoods.contains(m.toLowerCase())) score++;
    }
    return moods.isEmpty ? 0.5 : score / moods.length;
  }

  double _moodCalm(List<String> moods) {
    int score = 0;
    for (final m in moods) {
      if (_calmMoods.contains(m.toLowerCase())) score++;
    }
    return moods.isEmpty ? 0.5 : score / moods.length;
  }

  ImageMetrics _defaultMetrics() => const ImageMetrics(
        brightness: 0.5,
        contrast: 0.2,
        warmth: 0.0,
        avgBackgroundR: 128,
        avgBackgroundG: 128,
        avgBackgroundB: 128,
      );
}
