import 'package:flutter/material.dart';
import 'package:pulse_runner/main.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;

  GamePainter({required this.engine});

  @override
  void paint(Canvas canvas, Size size) {
    engine.screenSize = size;

    final paintPlayer = Paint()
      ..color = Colors.redAccent
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, 6);

    // Draw player
    canvas.drawCircle(
      Offset(engine.player.x, engine.player.y),
      engine.player.radius,
      paintPlayer,
    );

    // Draw obstacles
    final paintObstacle = Paint()..color = Colors.redAccent.withOpacity(0.8);
    for (var o in engine.obstacles) {
      canvas.drawRect(Rect.fromLTWH(o.x, 0, o.width, o.topHeight), paintObstacle);
      canvas.drawRect(
          Rect.fromLTWH(o.x, o.topHeight + o.gap, o.width, size.height), paintObstacle);
    }

    // Floor
    final floorPaint = Paint()..color = Colors.redAccent.withOpacity(0.5);
    canvas.drawRect(Rect.fromLTWH(0, size.height - 40, size.width, 40), floorPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AnimatedBackground extends StatelessWidget {
  final double progress;

  const AnimatedBackground({required this.progress, super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BackgroundPainter(progress: progress),
    );
  }
}

class BackgroundPainter extends CustomPainter {
  final double progress;

  BackgroundPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.redAccent.withOpacity(0.2)
      ..strokeWidth = 1;

    final spacing = 40.0;
    final shift = (progress * spacing) % spacing;

    for (double x = -shift; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = -shift; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
