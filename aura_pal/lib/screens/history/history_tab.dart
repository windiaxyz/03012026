import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../read/aura_result_screen.dart';
import '../read/palm_result_screen.dart';

class HistoryTab extends ConsumerStatefulWidget {
  const HistoryTab({super.key});

  @override
  ConsumerState<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends ConsumerState<HistoryTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AuraArchetype? _filterArchetype;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final readingState = ref.watch(readingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Aura Readings'),
            Tab(text: 'Palm Readings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAuraHistory(theme, readingState),
          _buildPalmHistory(theme, readingState),
        ],
      ),
    );
  }

  Widget _buildAuraHistory(ThemeData theme, ReadingState state) {
    var readings = state.auraHistory;

    if (_filterArchetype != null) {
      readings = readings
          .where((r) => r.auraArchetype == _filterArchetype)
          .toList();
    }

    return Column(
      children: [
        // Filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _filterArchetype == null,
                onSelected: (_) =>
                    setState(() => _filterArchetype = null),
              ),
              const SizedBox(width: 8),
              ...AuraArchetype.values.map((a) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(a.label),
                      selected: _filterArchetype == a,
                      selectedColor: a.color.withOpacity(0.3),
                      onSelected: (_) =>
                          setState(() => _filterArchetype = a),
                    ),
                  )),
            ],
          ),
        ),
        Expanded(
          child: readings.isEmpty
              ? Center(
                  child: Text(
                    'No aura readings yet',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: readings.length,
                  itemBuilder: (context, index) {
                    final reading = readings[index];
                    return _AuraReadingTile(reading: reading);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPalmHistory(ThemeData theme, ReadingState state) {
    final readings = state.palmHistory;

    return readings.isEmpty
        ? Center(
            child: Text(
              'No palm readings yet',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: readings.length,
            itemBuilder: (context, index) {
              final reading = readings[index];
              return _PalmReadingTile(reading: reading);
            },
          );
  }
}

class _AuraReadingTile extends StatelessWidget {
  final AuraReading reading;

  const _AuraReadingTile({required this.reading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMM d, y  h:mm a').format(reading.dateTime);

    return Card(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: reading.auraArchetype.color.withOpacity(0.3),
            border:
                Border.all(color: reading.auraArchetype.color, width: 2),
          ),
          child: Center(
            child: Text(
              '${reading.energyScore}',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: Text(
          '${reading.auraArchetype.label} — ${reading.auraArchetype.title}',
        ),
        subtitle: Text(dateStr),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AuraResultScreen(reading: reading),
          ),
        ),
      ),
    );
  }
}

class _PalmReadingTile extends StatelessWidget {
  final PalmReading reading;

  const _PalmReadingTile({required this.reading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMM d, y  h:mm a').format(reading.dateTime);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: const Icon(Icons.back_hand_outlined),
        ),
        title: Text('Palm Reading — ${(reading.qualityScore * 100).round()}%'),
        subtitle: Text(dateStr),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PalmResultScreen(reading: reading),
          ),
        ),
      ),
    );
  }
}
