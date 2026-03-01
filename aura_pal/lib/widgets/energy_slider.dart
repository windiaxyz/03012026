import 'package:flutter/material.dart';

/// Energy level slider (0–100).
class EnergySlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const EnergySlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Energy Level',
              style: theme.textTheme.titleSmall,
            ),
            Text(
              '$value',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 100,
          divisions: 100,
          label: '$value',
          onChanged: (v) => onChanged(v.round()),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Low', style: theme.textTheme.bodySmall),
            Text('High', style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}
