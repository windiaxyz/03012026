import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Profile section
          if (user != null) ...[
            _SectionHeader(title: 'Profile'),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(user.displayName),
              subtitle: user.zodiacSign != null
                  ? Text(user.zodiacSign!)
                  : const Text('No zodiac sign set'),
            ),
          ],

          _SectionHeader(title: 'Privacy'),
          SwitchListTile(
            secondary: const Icon(Icons.share),
            title: const Text('Share results with friends'),
            subtitle:
                const Text('Let friends see your derived aura summaries'),
            value: settings.shareResults,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setShareResults(v),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.image),
            title: const Text('Store thumbnails locally'),
            subtitle: const Text('Off by default for privacy'),
            value: settings.storeThumbnails,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setStoreThumbnails(v),
          ),

          _SectionHeader(title: 'Mode'),
          SwitchListTile(
            secondary: const Icon(Icons.cloud),
            title: const Text('Cloud Mode'),
            subtitle: Text(settings.cloudMode
                ? 'Not configured — add Firebase config files'
                : 'Local mode (all data stays on device)'),
            value: settings.cloudMode,
            onChanged: (v) {
              if (v) {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Cloud Mode'),
                    content: const Text(
                      'Cloud mode requires Firebase configuration files '
                      '(google-services.json for Android, '
                      'GoogleService-Info.plist for iOS). '
                      'These are not yet configured. '
                      'The toggle will be set, but cloud features will show '
                      '"Not configured" until setup is complete.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () {
                          ref
                              .read(settingsProvider.notifier)
                              .setCloudMode(true);
                          Navigator.pop(ctx);
                        },
                        child: const Text('Enable Anyway'),
                      ),
                    ],
                  ),
                );
              } else {
                ref.read(settingsProvider.notifier).setCloudMode(false);
              }
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.play_circle_outline),
            title: const Text('Demo Mode'),
            subtitle: const Text('Quick testing with fake readings'),
            value: settings.demoMode,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setDemoMode(v),
          ),

          _SectionHeader(title: 'Data'),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Export data as JSON'),
            onTap: () async {
              final storage = ref.read(storageServiceProvider);
              final json = await storage.exportAllDataAsJson();
              await Share.share(json, subject: 'AuraPal Data Export');
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever, color: theme.colorScheme.error),
            title: Text('Delete all data',
                style: TextStyle(color: theme.colorScheme.error)),
            onTap: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete All Data?'),
                content: const Text(
                  'This will permanently delete all your readings, '
                  'profile, and friends. This cannot be undone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                    ),
                    onPressed: () {
                      ref.read(userProvider.notifier).deleteAll();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Delete Everything'),
                  ),
                ],
              ),
            ),
          ),

          _SectionHeader(title: 'About'),
          const DisclaimerBanner(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Disclaimer'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _DisclaimerPage()),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('AuraPal v1.0.0'),
            subtitle: Text('Built with Flutter & Material 3'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _DisclaimerPage extends StatelessWidget {
  const _DisclaimerPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Disclaimer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline,
                size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'For Entertainment & Self-Reflection Only',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'AuraPal is an entertainment application designed for fun and '
              'personal self-reflection. The aura readings, palm readings, '
              'horoscopes, and compatibility scores provided by this app are '
              'generated using simple image analysis algorithms and '
              'template-based text generation.\n\n'
              'These readings are NOT:\n'
              '  • Medical diagnoses or health assessments\n'
              '  • Psychological evaluations\n'
              '  • Scientific measurements\n'
              '  • Predictions of future events\n'
              '  • Factual statements about your character or destiny\n\n'
              'The "aura" colors and interpretations are derived from basic '
              'image metrics (brightness, contrast, color temperature) combined '
              'with your mood selections. They are meant to be fun conversation '
              'starters and prompts for self-reflection.\n\n'
              'Privacy:\n'
              '  • Photos are processed on-device and are NOT uploaded or stored '
              'by default\n'
              '  • Only derived numeric metrics and text results are saved locally\n'
              '  • You control what data is shared with friends\n'
              '  • You can delete all data at any time from Settings\n\n'
              'If you are experiencing mental health concerns, please reach out '
              'to a qualified professional.\n\n'
              'Have fun exploring!',
            ),
          ],
        ),
      ),
    );
  }
}
