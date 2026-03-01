import 'package:flutter/material.dart';

/// Animated radial gradient glow overlay showing the aura color.
class AuraGlow extends StatefulWidget {
  final Color color;
  final double size;
  final int energyScore;

  const AuraGlow({
    super.key,
    required this.color,
    this.size = 200,
    this.energyScore = 50,
  });

  @override
  State<AuraGlow> createState() => _AuraGlowState();
}

class _AuraGlowState extends State<AuraGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000 + (100 - widget.energyScore) * 20),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final scale = _pulseAnimation.value;
        return Container(
          width: widget.size * scale,
          height: widget.size * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withOpacity(0.6),
                widget.color.withOpacity(0.3),
                widget.color.withOpacity(0.1),
                widget.color.withOpacity(0.0),
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        );
      },
    );
  }
}
