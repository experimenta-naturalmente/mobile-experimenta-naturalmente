import 'package:flutter/material.dart';

/// Fundo das abas de detalhe da experiência: folha suave à esquerda e um
/// círculo verde no canto inferior direito, sobreposto à folha.
/// Medidas proporcionais à largura da tela.
class ExperienceDetailsBackground extends StatelessWidget {
  const ExperienceDetailsBackground({super.key});

  static const _circleColor = Color(0xFFE9FFCA);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final circleSize = w * 1.17;

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(child: Container(color: Colors.white)),
          Positioned(
            top: w * 0.115,
            left: 0,
            width: w * 0.529,
            child: Image.asset(
              'assets/backgrounds/leaf_red_soft.png',
              fit: BoxFit.fitWidth,
            ),
          ),
          Positioned(
            bottom: -w * 0.489,
            left: w * 0.377,
            child: Container(
              width: circleSize,
              height: circleSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _circleColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
