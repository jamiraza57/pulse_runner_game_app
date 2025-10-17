import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pulse_runner/screens/splash_screen.dart';
import 'package:pulse_runner/widgets/game_painter.dart';
import 'package:pulse_runner/widgets/glow_text.dart';
import 'package:pulse_runner/widgets/neon_badge.dart';
import 'package:pulse_runner/widgets/small_neon_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(PulseRunnerApp());

class PulseRunnerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pulse Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'Roboto',
      ),
      home: SplashScreen(),
    );
  }
}

class GamePage extends StatefulWidget {
  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Timer _spawnTimer = Timer(Duration.zero, () {});
  final GameEngine _engine = GameEngine();
  bool _isRunning = false;
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(hours: 1))
      ..addListener(() {
        _engine.update(_controller.lastElapsedDuration ?? Duration.zero);
        if (mounted) setState(() {});
      });
    _resetSpawnTimer();
    _loadHighScore();
  }

  void _resetSpawnTimer() {
    _spawnTimer.cancel();
    _spawnTimer = Timer.periodic(Duration(milliseconds: 1400), (t) {
      if (_isRunning) _engine.spawnObstacle();
    });
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _highScore = prefs.getInt('highScore') ?? 0);
  }

  Future<void> _saveHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', score);
    setState(() => _highScore = score);
  }

  @override
  void dispose() {
    _controller.dispose();
    _spawnTimer.cancel();
    super.dispose();
  }

  void _start() {
    _engine.reset();
    _isRunning = true;
    _controller.repeat();
    _resetSpawnTimer();
  }

  void _pause() {
    _isRunning = false;
    _controller.stop();
  }

  void _resume() {
    _isRunning = true;
    _controller.repeat();
  }

  void _onTap() {
    if (!_isRunning) {
      _start();
    } else if (_engine.isGameOver) {
      if (_engine.score > _highScore) {
        _saveHighScore(_engine.score);
      }
      _start();
    } else {
      _engine.playerJump();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      onLongPressStart: (_) => _engine.playerFly = true,
      onLongPressEnd: (_) => _engine.playerFly = false,
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: AnimatedBackground(progress: _engine.backgroundProgress)),
              Positioned.fill(
                child: CustomPaint(
                  painter: GamePainter(engine: _engine),
                ),
              ),
              Positioned(
                top: 18,
                left: 18,
                right: 18,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      NeonBadge(icon: Icons.whatshot, label: 'Pulse Runner'),
                      Row(
                        children: [
                          NeonBadge(icon: Icons.favorite, label: '${_engine.lives}'),
                          SizedBox(width: 8),
                          NeonBadge(icon: Icons.show_chart, label: '${_engine.score}'),
                          SizedBox(width: 8),
                          NeonBadge(icon: Icons.star, label: 'Best $_highScore'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (!_isRunning || _engine.isGameOver)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_engine.isGameOver) ...[
                        GlowText('GAME OVER', size: 48),
                        SizedBox(height: 8),
                        GlowText('Score: ${_engine.score}', size: 22),
                        if (_engine.score > _highScore)
                          GlowText('NEW HIGH SCORE!', size: 22),
                        SizedBox(height: 16),
                        SmallNeonButton(label: 'RESTART', onTap: _start),
                      ] else ...[
                        GlowText('TAP OR HOLD TO PLAY', size: 28),
                        SizedBox(height: 12),
                        SmallNeonButton(label: 'PLAY', onTap: _start),
                      ]
                    ],
                  ),
                ),
              Positioned(
                bottom: 20,
                right: 20,
                child: GestureDetector(
                  onTap: () {
                    if (!_isRunning) return;
                    if (_controller.isAnimating) {
                      _pause();
                    } else {
                      _resume();
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black.withOpacity(0.5),
                      border: Border.all(color: Colors.redAccent.shade200.withOpacity(0.6)),
                    ),
                    child: Icon(_controller.isAnimating ? Icons.pause : Icons.play_arrow, color: Colors.redAccent, size: 28),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// NeonBadge, GlowText, SmallNeonButton same as before
// GameEngine, Player, Obstacle, GamePainter, AnimatedBackground, BackgroundPainter
// modified below

class GameEngine {
  Size screenSize = Size(360, 640);
  Player player = Player();
  final List<Obstacle> obstacles = [];
  int score = 0;
  int lives = 3;
  bool isGameOver = false;
  double backgroundProgress = 0.0;
  Duration _last = Duration.zero;
  final Random _rand = Random();
  bool playerFly = false;

  void reset() {
    obstacles.clear();
    player = Player();
    score = 0;
    lives = 3;
    isGameOver = false;
    backgroundProgress = 0.0;
    _last = Duration.zero;
    playerFly = false;
  }

  void update(Duration elapsed) {
    final dt = (elapsed - _last).inMilliseconds / 1000.0;
    _last = elapsed;
    if (isGameOver) return;

    backgroundProgress += dt * 0.2;
    player.update(dt, screenSize, playerFly);

    for (final o in obstacles) {
      o.x -= o.speed * dt;
    }
    obstacles.removeWhere((o) => o.x + o.width < 0);

    for (final o in obstacles) {
      if (!o.passed && o.x + o.width < player.x) {
        score += 1;
        o.passed = true;
      }
      if (o.collides(player.getRect())) {
        lives -= 1;
        o.hit = true;
        if (lives <= 0) {
          isGameOver = true;
        } else {
          player.vy = -200;
        }
      }
    }
  }

 void spawnObstacle() {
  if (isGameOver) return;

  final gap = 120 + _rand.nextInt(70);
  final topHeight = 80 + _rand.nextInt(220);

  final o = Obstacle(
    x: screenSize.width + 40,
    width: 60,
    topHeight: topHeight.toDouble(),
    gap: gap.toDouble(),
    speed: (180 + score * 2 + _rand.nextInt(60)).toDouble(), // <-- fixed
  );

  obstacles.add(o);
}


  void playerJump() {
    if (isGameOver) return;
    player.jump();
  }
}

class Player {
  double x = 80;
  double y = 300;
  double vy = 0;
  double radius = 18;

  void update(double dt, Size screen, bool fly) {
    final gravity = 700.0;
    if (fly) {
      vy -= 600 * dt;
    } else {
      vy += gravity * dt;
    }
    y += vy * dt;

    final floorY = screen.height - 60;
    if (y + radius > floorY) {
      y = floorY - radius;
      vy = 0;
    }
    if (y - radius < 0) {
      y = radius;
      vy = 0;
    }
  }

  void jump() {
    vy = -320;
  }

  Rect getRect() => Rect.fromCircle(center: Offset(x, y), radius: radius);
}

class Obstacle {
  double x;
  double width;
  double topHeight;
  double gap;
  double speed;
  bool passed = false;
  bool hit = false;

  Obstacle({required this.x, required this.width, required this.topHeight, required this.gap, required this.speed});

  bool collides(Rect playerRect) {
    final topRect = Rect.fromLTWH(x, 0, width, topHeight);
    final bottomRect = Rect.fromLTWH(x, topHeight + gap, width, 2000);
    return playerRect.overlaps(topRect) || playerRect.overlaps(bottomRect);
  }
}

// GamePainter, AnimatedBackground, BackgroundPainter remain same