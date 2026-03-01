import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  String? _selectedZodiac;
  int _page = 0;

  static const _zodiacSigns = [
    'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo',
    'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _page == 0 ? _buildWelcome(theme) : _buildProfile(theme),
        ),
      ),
    );
  }

  Widget _buildWelcome(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.auto_awesome,
          size: 80,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 24),
        Text(
          'Welcome to AuraPal',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          'Discover your aura, explore palm insights, and connect with friends '
          'through daily horoscopes.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        const DisclaimerBanner(),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: () => setState(() => _page = 1),
          child: const Text('Get Started'),
        ),
      ],
    );
  }

  Widget _buildProfile(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Create Your Profile',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedZodiac,
          decoration: const InputDecoration(
            labelText: 'Zodiac Sign (optional)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.stars_outlined),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Skip')),
            ..._zodiacSigns.map((s) => DropdownMenuItem(
                  value: s.toLowerCase(),
                  child: Text(s),
                )),
          ],
          onChanged: (v) => setState(() => _selectedZodiac = v),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: _nameController.text.trim().isEmpty ? null : _createProfile,
          child: const Text('Continue'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _skipToDemo,
          child: const Text('Skip — Use Demo Mode'),
        ),
      ],
    );
  }

  Future<void> _createProfile() async {
    await ref.read(userProvider.notifier).createProfile(
          displayName: _nameController.text.trim(),
          zodiacSign: _selectedZodiac,
        );
  }

  Future<void> _skipToDemo() async {
    await ref.read(userProvider.notifier).createProfile(
          displayName: 'Aura Explorer',
          zodiacSign: 'aquarius',
        );
    await ref.read(settingsProvider.notifier).setDemoMode(true);
    // Pre-populate demo friends
    await ref.read(friendsProvider.notifier).addMockFriends();
  }
}
