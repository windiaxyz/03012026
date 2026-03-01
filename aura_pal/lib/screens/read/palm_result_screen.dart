import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';

class PalmResultScreen extends StatelessWidget {
  final PalmReading reading;

  const PalmResultScreen({super.key, required this.reading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Your Palm Reading')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quality indicator
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.back_hand,
                        color: theme.colorScheme.onPrimaryContainer),
                    const SizedBox(width: 12),
                    Text(
                      'Reading Quality: ${(reading.qualityScore * 100).round()}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Trait cards
            Text('Your Traits', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...reading.traitCards.map((card) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _traitIcon(card),
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              Text(card, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                )),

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

  IconData _traitIcon(String card) {
    if (card.startsWith('Heart:')) return Icons.favorite_outline;
    if (card.startsWith('Mind:')) return Icons.psychology_outlined;
    if (card.startsWith('Vitality:')) return Icons.local_fire_department;
    return Icons.star_outline;
  }
}
