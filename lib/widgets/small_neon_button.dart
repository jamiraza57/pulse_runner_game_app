import 'package:flutter/material.dart';

class SmallNeonButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const SmallNeonButton({required this.label, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.redAccent.withOpacity(0.6),
            width: 2,
          ),
          color: Colors.black.withOpacity(0.4),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            shadows: [
              Shadow(
                color: Colors.redAccent.withOpacity(0.8),
                blurRadius: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}