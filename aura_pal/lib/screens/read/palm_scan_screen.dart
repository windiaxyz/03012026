import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/palm_engine.dart';
import '../../widgets/widgets.dart';
import 'palm_result_screen.dart';

class PalmScanScreen extends ConsumerStatefulWidget {
  const PalmScanScreen({super.key});

  @override
  ConsumerState<PalmScanScreen> createState() => _PalmScanScreenState();
}

class _PalmScanScreenState extends ConsumerState<PalmScanScreen> {
  final _picker = ImagePicker();
  int _step = 0; // 0=capture, 1=heart, 2=head, 3=life, 4=processing

  String? _heartLine;
  String? _headLine;
  String? _lifeLine;
  double _qualityScore = 0.75;
  bool _photoCaptured = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_step == 0 ? 'Palm Scan' : 'Palm Reading Q&A'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _buildStep(theme, settings),
      ),
    );
  }

  Widget _buildStep(ThemeData theme, AppSettings settings) {
    switch (_step) {
      case 0:
        return _buildCaptureStep(theme, settings);
      case 1:
        return _buildHeartLineStep(theme);
      case 2:
        return _buildHeadLineStep(theme);
      case 3:
        return _buildLifeLineStep(theme);
      case 4:
        return const Center(
          child: Column(
            children: [
              SizedBox(height: 48),
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Reading your palm...'),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCaptureStep(ThemeData theme, AppSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DisclaimerBanner(compact: true),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(Icons.back_hand_outlined,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  'Hold your palm flat with fingers slightly spread.\n'
                  'Use good lighting for best results.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _capturePalm(ImageSource.camera),
          icon: const Icon(Icons.camera_alt),
          label: const Text('Capture Palm Photo'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _capturePalm(ImageSource.gallery),
          icon: const Icon(Icons.photo_library),
          label: const Text('Pick from Gallery'),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () {
            // Skip photo — go straight to Q&A
            setState(() {
              _step = 1;
              _photoCaptured = false;
            });
          },
          icon: const Icon(Icons.skip_next),
          label: const Text('Skip Photo — Answer Questions Only'),
        ),
        if (settings.demoMode) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _runDemo,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Demo (no camera needed)'),
          ),
        ],
      ],
    );
  }

  Widget _buildHeartLineStep(ThemeData theme) {
    return _buildQuestionStep(
      theme: theme,
      title: 'Heart Line',
      description: 'Look at the topmost horizontal line on your palm, '
          'running from under the pinky toward the index finger.',
      options: PalmEngine.heartLineOptions,
      selectedValue: _heartLine,
      onSelected: (val) {
        setState(() {
          _heartLine = val;
          _step = 2;
        });
      },
    );
  }

  Widget _buildHeadLineStep(ThemeData theme) {
    return _buildQuestionStep(
      theme: theme,
      title: 'Head Line',
      description: 'The middle line running across your palm. '
          'Does it appear more straight or curved?',
      options: PalmEngine.headLineOptions,
      selectedValue: _headLine,
      onSelected: (val) {
        setState(() {
          _headLine = val;
          _step = 3;
        });
      },
    );
  }

  Widget _buildLifeLineStep(ThemeData theme) {
    return _buildQuestionStep(
      theme: theme,
      title: 'Life Line',
      description: 'The curved line arcing from between thumb and index finger. '
          'Does it appear deep and clear, or light and gentle?',
      options: PalmEngine.lifeLineOptions,
      selectedValue: _lifeLine,
      onSelected: (val) {
        setState(() {
          _lifeLine = val;
        });
        _processReading();
      },
    );
  }

  Widget _buildQuestionStep({
    required ThemeData theme,
    required String title,
    required String description,
    required List<(String, String)> options,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(description, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 24),
        ...options.map((opt) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => onSelected(opt.$1),
                child: Text(opt.$2),
              ),
            )),
      ],
    );
  }

  Future<void> _capturePalm(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return;

      // Compute quality heuristic from the image
      final bytes = await File(image.path).readAsBytes();
      final metricsService = ref.read(imageMetricsServiceProvider);
      final metrics = metricsService.computeFromBytes(bytes);
      final palmEngine = ref.read(palmEngineProvider);
      _qualityScore = palmEngine.computeQuality(metrics);

      setState(() {
        _step = 1;
        _photoCaptured = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _processReading() async {
    setState(() => _step = 4);

    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final reading = await ref.read(readingProvider.notifier).processPalmReading(
            traits: PalmTraits(
              heartLine: _heartLine!,
              headLine: _headLine!,
              lifeLine: _lifeLine!,
            ),
            qualityScore: _qualityScore,
          );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PalmResultScreen(reading: reading),
          ),
        );
      }
    } catch (e) {
      setState(() => _step = 0);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _runDemo() async {
    setState(() => _step = 4);
    await Future.delayed(const Duration(milliseconds: 500));

    final reading =
        await ref.read(readingProvider.notifier).processPalmDemo();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PalmResultScreen(reading: reading),
        ),
      );
    }
  }
}
