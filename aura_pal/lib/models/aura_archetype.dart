import 'package:flutter/material.dart';

enum AuraArchetype {
  blue('Blue', 'The Thinker', Color(0xFF4A90D9), 'Calm, analytical, and introspective'),
  green('Green', 'The Healer', Color(0xFF4CAF50), 'Nurturing, balanced, and growth-oriented'),
  purple('Purple', 'The Mystic', Color(0xFF9C27B0), 'Intuitive, creative, and spiritually aware'),
  yellow('Yellow', 'The Optimist', Color(0xFFFFEB3B), 'Joyful, energetic, and intellectually curious'),
  orange('Orange', 'The Creator', Color(0xFFFF9800), 'Passionate, adventurous, and socially magnetic'),
  red('Red', 'The Warrior', Color(0xFFF44336), 'Bold, driven, and intensely focused'),
  indigo('Indigo', 'The Visionary', Color(0xFF3F51B5), 'Wise, perceptive, and deeply empathetic');

  const AuraArchetype(this.label, this.title, this.color, this.shortDescription);

  final String label;
  final String title;
  final Color color;
  final String shortDescription;

  String get hexColor => '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
}
