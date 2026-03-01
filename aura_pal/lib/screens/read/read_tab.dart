import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import 'aura_scan_screen.dart';
import 'palm_scan_screen.dart';
import 'aura_result_screen.dart';

class ReadTab extends ConsumerWidget {
  const ReadTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final readingState = ref.watch(readingProvider);
    final user = ref.watch(userProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AuraPal'),
        actions: [
          if (settings.demoMode)
            Chip(
              label: const Text('Demo'),
              backgroundColor: theme.colorScheme.tertiaryContainer,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (user != null)
              Text(
                'Hello, ${user.displayName}',
                style: theme.textTheme.headlineSmall,
              ),
            const SizedBox(height: 8),
            const DisclaimerBanner(compact: true),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.face,
                    label: 'Selfie Aura',
                    color: theme.colorScheme.primaryContainer,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AuraScanScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.back_hand_outlined,
                    label: 'Palm Scan',
                    color: theme.colorScheme.secondaryContainer,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PalmScanScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (settings.demoMode) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final reading =
                      await ref.read(readingProvider.notifier).processAuraDemo();
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AuraResultScreen(reading: reading),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Quick Demo Reading'),
              ),
            ],

            const SizedBox(height: 24),

            // Today card
            if (readingState.todayProfile != null) ...[
              Text('Today', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _TodayCard(readingState: readingState),
            ] else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 48,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No reading today yet',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Take a selfie aura or palm scan to get started!',
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Horoscope section
            if (readingState.todayProfile?.horoscope != null) ...[
              const SizedBox(height: 24),
              Text('Daily Horoscope', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _HoroscopeCard(
                  horoscope: readingState.todayProfile!.horoscope!),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(icon, size: 40),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final ReadingState readingState;

  const _TodayCard({required this.readingState});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aura = readingState.latestAura;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: aura != null
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AuraResultScreen(reading: aura),
                  ),
                )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (aura != null)
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: aura.auraArchetype.color.withOpacity(0.3),
                    border: Border.all(
                      color: aura.auraArchetype.color,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${aura.energyScore}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (aura != null) ...[
                      Text(
                        '${aura.auraArchetype.label} — ${aura.auraArchetype.title}',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        aura.auraArchetype.shortDescription,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    if (readingState.latestPalm != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Palm reading available',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoroscopeCard extends StatelessWidget {
  final dynamic horoscope;

  const _HoroscopeCard({required this.horoscope});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final h = horoscope;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.stars, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Theme: ${h.focusTheme}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Lucky: ${h.luckyColor}',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(h.text, style: theme.textTheme.bodyMedium),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Do',
                          style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.green[700])),
                      Text(h.doAdvice, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Don\'t',
                          style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.red[700])),
                      Text(h.dontAdvice, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
