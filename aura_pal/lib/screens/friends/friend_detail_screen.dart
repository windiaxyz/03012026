import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../services/services.dart';
import '../../providers/providers.dart';

class FriendDetailScreen extends ConsumerWidget {
  final FriendProfile friend;

  const FriendDetailScreen({super.key, required this.friend});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final summary = friend.latestSharedSummary;
    final friendEngine = ref.read(friendEngineProvider);

    Color auraColor = theme.colorScheme.outline;
    if (summary?.auraHexColor != null) {
      try {
        final hex = summary!.auraHexColor!.replaceFirst('#', '');
        auraColor = Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }

    final compatSummary = friend.compatibilityScore != null
        ? friendEngine.generateCompatibilitySummary(friend.compatibilityScore!)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(friend.displayName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Avatar & name
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: auraColor.withOpacity(0.2),
                    child: Text(
                      friend.displayName.isNotEmpty
                          ? friend.displayName[0].toUpperCase()
                          : '?',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: auraColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    friend.displayName,
                    style: theme.textTheme.headlineSmall,
                  ),
                  if (friend.zodiacSign != null)
                    Text(
                      friend.zodiacSign!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Aura summary
            if (summary?.auraArchetypeName != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Latest Aura',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: auraColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            summary!.auraArchetypeName!.toUpperCase(),
                            style: theme.textTheme.titleMedium,
                          ),
                          if (summary.energyScore != null) ...[
                            const Spacer(),
                            Text(
                              'Energy: ${summary.energyScore}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            if (summary?.horoscopeSnippet != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Today's Horoscope",
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Text(summary!.horoscopeSnippet!),
                    ],
                  ),
                ),
              ),
            ],

            // Compatibility
            if (friend.compatibilityScore != null) ...[
              const SizedBox(height: 24),
              Text('Compatibility', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '${friend.compatibilityScore}%',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: friend.compatibilityScore! / 100,
                        backgroundColor:
                            theme.colorScheme.onPrimaryContainer.withOpacity(0.1),
                      ),
                    ],
                  ),
                ),
              ),
              if (compatSummary != null) ...[
                const SizedBox(height: 12),
                _CompatCard(
                  icon: Icons.thumb_up,
                  title: 'Great for',
                  body: compatSummary['greatFor']!,
                  color: Colors.green,
                ),
                _CompatCard(
                  icon: Icons.warning_amber,
                  title: 'Watch out for',
                  body: compatSummary['watchOut']!,
                  color: Colors.orange,
                ),
                _CompatCard(
                  icon: Icons.lightbulb_outline,
                  title: 'Try this',
                  body: compatSummary['tryThis']!,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],

            const SizedBox(height: 24),
            Text(
              'For entertainment and self-reflection only',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;

  const _CompatCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
