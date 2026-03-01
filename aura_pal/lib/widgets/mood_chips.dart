import 'package:flutter/material.dart';

/// Selectable mood chip row (up to 3 selections).
class MoodChips extends StatelessWidget {
  final List<String> available;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final int maxSelections;

  const MoodChips({
    super.key,
    required this.available,
    required this.selected,
    required this.onChanged,
    this.maxSelections = 3,
  });

  static const defaultMoods = [
    'Calm',
    'Happy',
    'Reflective',
    'Energetic',
    'Creative',
    'Peaceful',
    'Excited',
    'Passionate',
    'Confident',
    'Relaxed',
    'Meditative',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: available.map((mood) {
        final isSelected = selected.contains(mood);
        return FilterChip(
          label: Text(mood),
          selected: isSelected,
          onSelected: (value) {
            final newSelection = List<String>.from(selected);
            if (value) {
              if (newSelection.length < maxSelections) {
                newSelection.add(mood);
              }
            } else {
              newSelection.remove(mood);
            }
            onChanged(newSelection);
          },
        );
      }).toList(),
    );
  }
}
