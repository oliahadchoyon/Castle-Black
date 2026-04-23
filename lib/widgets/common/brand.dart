import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';

class CastleLogo extends StatelessWidget {
  final double size;
  const CastleLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => CB.silverGrad.createShader(bounds),
      child: Icon(Icons.fort_rounded, size: size, color: Colors.white),
    );
  }
}

class SectionHead extends StatelessWidget {
  final String title;
  const SectionHead({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: CB.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Divider(color: CB.border, thickness: 1)),
      ],
    );
  }
}
