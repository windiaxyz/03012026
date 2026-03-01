import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';

class AuraResultScreen extends StatelessWidget {
  final AuraReading reading;

  const AuraResultScreen({super.key, required this.reading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final archetype = reading.auraArchetype;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Aura Reading')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Aura glow
            Stack(
              alignment: Alignment.center,
              children: [
                AuraGlow(
                  color: archetype.color,
                  size: 220,
                  energyScore: reading.energyScore,
                ),
                Column(
                  children: [
                    Text(
                      archetype.label,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: archetype.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      archetype.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Energy score
            Card(
              color: archetype.color.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bolt, color: archetype.color),
                    const SizedBox(width: 8),
                    Text(
                      'Energy Score: ${reading.energyScore}/100',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Mood tags
            if (reading.moodTags.isNotEmpty)
              Wrap(
                spacing: 8,
                children: reading.moodTags
                    .map((tag) => Chip(label: Text(tag)))
                    .toList(),
              ),

            const SizedBox(height: 24),

            // Interpretation
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interpretation',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reading.interpretation,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Journal prompts
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Journal Prompts',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final prompt in reading.prompts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.edit_note,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(prompt,
                                  style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            const DisclaimerBanner(compact: true),
            const SizedBox(height: 16),

            FilledButton(
              onPressed: () => Navigator.of(context).popUntil(
                (route) => route.isFirst,
              ),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
