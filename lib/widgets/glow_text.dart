import 'package:flutter/material.dart';

class GlowText extends StatelessWidget {
  final String text;
  final double size;

  const GlowText(this.text, {required this.size, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.bold,
        color: Colors.redAccent,
        shadows: [
          Shadow(
            color: Colors.redAccent.withOpacity(0.8),
            blurRadius: 12,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}