import 'package:flutter/material.dart';

/// Fundo com dois semi-círculos verdes: um no topo e outro na base, centralizados.
class TopBottomCircle extends StatelessWidget {
  const TopBottomCircle({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final circleSize = screenWidth * 1.35;
    final color = Theme.of(context)
        .colorScheme
        .primaryContainer
        .withOpacity(0.45);

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -circleSize * 0.58,
            left: (screenWidth - circleSize) / 2,
            child: _Circle(size: circleSize, color: color),
          ),
          Positioned(
            bottom: -circleSize * 0.58,
            left: (screenWidth - circleSize) / 2,
            child: _Circle(size: circleSize, color: color),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
