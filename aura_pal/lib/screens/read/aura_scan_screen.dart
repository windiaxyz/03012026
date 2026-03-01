import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import 'aura_result_screen.dart';

class AuraScanScreen extends ConsumerStatefulWidget {
  const AuraScanScreen({super.key});

  @override
  ConsumerState<AuraScanScreen> createState() => _AuraScanScreenState();
}

class _AuraScanScreenState extends ConsumerState<AuraScanScreen> {
  final _picker = ImagePicker();
  List<String> _selectedMoods = [];
  int _energyLevel = 50;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Selfie Aura Scan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DisclaimerBanner(compact: true),
            const SizedBox(height: 16),

            // Mood selection
            Text('How are you feeling? (select up to 3)',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            MoodChips(
              available: MoodChips.defaultMoods,
              selected: _selectedMoods,
              onChanged: (moods) => setState(() => _selectedMoods = moods),
            ),

            const SizedBox(height: 24),

            // Energy slider
            EnergySlider(
              value: _energyLevel,
              onChanged: (v) => setState(() => _energyLevel = v),
            ),

            const SizedBox(height: 32),

            // Capture buttons
            if (_isProcessing)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Analyzing your aura...'),
                  ],
                ),
              )
            else ...[
              FilledButton.icon(
                onPressed: () => _captureAndProcess(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Selfie'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _captureAndProcess(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Pick from Gallery'),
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
          ],
        ),
      ),
    );
  }

  Future<void> _captureAndProcess(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => _isProcessing = true);

      final bytes = await File(image.path).readAsBytes();

      // Process on-device — image bytes are not stored
      final reading = await ref.read(readingProvider.notifier).processAuraScan(
            imageBytes: bytes,
            moodTags: _selectedMoods,
            energySlider: _energyLevel,
          );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AuraResultScreen(reading: reading),
          ),
        );
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _runDemo() async {
    setState(() => _isProcessing = true);
    // Simulate brief processing time
    await Future.delayed(const Duration(milliseconds: 500));

    final reading =
        await ref.read(readingProvider.notifier).processAuraDemo();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AuraResultScreen(reading: reading),
        ),
      );
    }
  }
}
