import 'package:flutter/material.dart';

class NeonBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const NeonBadge({required this.icon, required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black.withOpacity(0.5),
        border: Border.all(
          color: Colors.redAccent.withOpacity(0.6),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.redAccent, size: 20),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.redAccent.withOpacity(0.7),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}