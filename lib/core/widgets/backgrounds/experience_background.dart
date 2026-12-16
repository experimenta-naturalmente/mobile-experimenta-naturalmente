import 'package:flutter/material.dart';

/// Fundo da lista de experiências: um círculo no topo, outro na base
/// e a gralha-azul ao centro. Medidas proporcionais à largura da tela.
class ExperienceBackground extends StatelessWidget {
  const ExperienceBackground({super.key});

  static const _topCircleColor = Color(0xFFDEF8B7);
  static const _bottomCircleColor = Color(0xFFE9FFCA);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final circleSize = w * 1.64;

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(child: Container(color: Colors.white)),
          Positioned(
            top: -w * 0.914,
            left: -w * 0.53,
            child: _Circle(size: circleSize, color: _topCircleColor),
          ),
          Positioned(
            bottom: -w * 1.12,
            left: -w * 0.053,
            child: _Circle(size: circleSize, color: _bottomCircleColor),
          ),
          Positioned(
            top: w * 0.603,
            left: w * 0.084,
            width: w * 0.919,
            child: Image.asset(
              'assets/images/gralha_azul.png',
              fit: BoxFit.fitWidth,
            ),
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
