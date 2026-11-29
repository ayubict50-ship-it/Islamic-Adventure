import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const SiratActionGameApp());
}

class SiratActionGameApp extends StatelessWidget {
  const SiratActionGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sirat: Path of the Soul',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
      ),
      home: const VillageSiratGamePage(),
    );
  }
}

enum ObstacleKind {
  falsehood('মিথ্যার ছায়া', Color(0xFFEF4444), Icons.visibility_off),
  greed('লোভের ফাঁদ', Color(0xFFF59E0B), Icons.monetization_on),
  pride('অহংকারের শিল', Color(0xFF7C3AED), Icons.shield),
  envy('হিংসার ধোঁয়া', Color(0xFF334155), Icons.cloud);

  final String label;
  final Color color;
  final IconData icon;
  const ObstacleKind(this.label, this.color, this.icon);
}

class GameObstacle {
  double x; // 0.0 (left) to 1.0 (right)
  double y; // 0.0 (top) to 1.0 (bottom)
  final ObstacleKind kind;
  final bool isNoorToken;

  GameObstacle({
    required this.x,
    required this.y,
    required this.kind,
    this.isNoorToken = false,
  });
}

class CloudPuff {
  double x;
  double y;
  double size;
  double speed;

  CloudPuff({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
  });
}

class VillageSiratGamePage extends StatefulWidget {
  const VillageSiratGamePage({super.key});

  @override
  State<VillageSiratGamePage> createState() => _VillageSiratGamePageState();
}

class _VillageSiratGamePageState extends State<VillageSiratGamePage> {
  final Random _rng = Random();
  Timer? _ticker;

  // Player state (10-11 yrs village runner)
  double playerX = 0.5; // 0.15 to 0.85
  double playerY = 0.76;
  bool isJumping = false;
  double jumpVelocity = 0.0;
  int noorScore = 0;
  int bestNoor = 0;
  int hearts = 3;
  int level = 1;
  String statusMessage = 'বয়স ১০–১১: গ্রামের পথ ধরে নূর কুড়ান, বাধা এড়ান!';

  bool isPlaying = false;
  bool isGameOver = false;

  // Horizontal movement flags from buttons
  bool moveLeft = false;
  bool moveRight = false;

  final List<GameObstacle> _items = [];
  final List<CloudPuff> _clouds = [];
  int _spawnCounter = 0;
  double _roadScroll = 0.0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      _clouds.add(
        CloudPuff(
          x: _rng.nextDouble(),
          y: 0.06 + _rng.nextDouble() * 0.18,
          size: 36 + _rng.nextDouble() * 26,
          speed: 0.0015 + _rng.nextDouble() * 0.002,
        ),
      );
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startNewGame() {
    _ticker?.cancel();
    setState(() {
      playerX = 0.5;
      playerY = 0.76;
      isJumping = false;
      jumpVelocity = 0.0;
      noorScore = 0;
      hearts = 3;
      level = 1;
      isPlaying = true;
      isGameOver = false;
      _items.clear();
      _spawnCounter = 0;
      statusMessage = 'লেভেল ১ • গ্রামের মেঠোপথ: সত্য ও হালাল নূর ধরুন';
    });

    _ticker = Timer.periodic(const Duration(milliseconds: 24), (_) {
      _updateFrame();
    });
  }

  void _triggerJump() {
    if (!isPlaying || isGameOver) return;
    if (!isJumping) {
      setState(() {
        isJumping = true;
        jumpVelocity = -0.042;
      });
    }
  }

  void _updateFrame() {
    if (!isPlaying || isGameOver) return;

    setState(() {
      final double speedFactor = 0.011 + (level - 1) * 0.0022;
      _roadScroll = (_roadScroll + speedFactor * 1.4) % 1.0;

      // Update clouds
      for (final c in _clouds) {
        c.x -= c.speed;
        if (c.x < -0.2) {
          c.x = 1.15;
          c.y = 0.05 + _rng.nextDouble() * 0.18;
        }
      }

      // Horizontal movement
      const double horizontalStep = 0.024;
      if (moveLeft) {
        playerX = (playerX - horizontalStep).clamp(0.18, 0.82);
      }
      if (moveRight) {
        playerX = (playerX + horizontalStep).clamp(0.18, 0.82);
      }

      // Jump physics
      if (isJumping) {
        playerY += jumpVelocity;
        jumpVelocity += 0.0032;
        if (playerY >= 0.76) {
          playerY = 0.76;
          isJumping = false;
          jumpVelocity = 0.0;
        }
      }

      // Spawn obstacles & Noor tokens
      _spawnCounter++;
      final int spawnInterval = max(18, 36 - level * 2);
      if (_spawnCounter >= spawnInterval) {
        _spawnCounter = 0;
        final double laneX = 0.22 + _rng.nextDouble() * 0.56;
        final bool spawnNoor = _rng.nextDouble() < 0.42;
        final ObstacleKind kind =
            ObstacleKind.values[_rng.nextInt(ObstacleKind.values.length)];

        _items.add(
          GameObstacle(
            x: laneX,
            y: 0.28,
            kind: kind,
            isNoorToken: spawnNoor,
          ),
        );
      }

      // Move items down road with perspective scale
      final List<GameObstacle> remaining = [];
      for (final item in _items) {
        item.y += speedFactor;

        // Check collision near player plane
        final bool nearY = (item.y - playerY).abs() < 0.055;
        final bool nearX = (item.x - playerX).abs() < 0.095;

        if (nearY && nearX) {
          if (item.isNoorToken) {
            noorScore += 10;
            if (noorScore > bestNoor) {
              bestNoor = noorScore;
            }
            final int newLevel = (noorScore ~/ 60) + 1;
            if (newLevel > level) {
              level = newLevel;
              statusMessage =
                  'লেভেল $level শুরু! গতি ও পরীক্ষা বেড়েছে—ধৈর্য ধরুন!';
            } else {
              statusMessage = 'নূর +১০! সৎ ও হালাল পথে আলো বাড়ছে।';
            }
          } else {
            // If jumping high enough, low traps can sometimes be cleared
            if (!isJumping || item.y > playerY + 0.01) {
              hearts -= 1;
              statusMessage =
                  'সতর্ক! "${item.kind.label}" সামনে এসেছিল (হার্ট -১)';
              if (hearts <= 0) {
                hearts = 0;
                isGameOver = true;
                isPlaying = false;
                _ticker?.cancel();
              }
            }
          }
          continue;
        }

        if (item.y < 1.05) {
          remaining.add(item);
        }
      }
      _items
        ..clear()
        ..addAll(remaining);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B132B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        title: const Text(
          'Sirat: Path of the Soul',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                'রেকর্ড: $bestNoor',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top HUD Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFF132A2E),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    3,
                    (i) => Icon(
                      i < hearts ? Icons.favorite : Icons.favorite_border,
                      color: i < hearts ? Colors.redAccent : Colors.white38,
                      size: 22,
                    ),
                  ),
                ),
                Text(
                  'লেভেল $level',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'নূর: $noorScore',
                  style: const TextStyle(
                    color: Color(0xFF5EEAD4),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: const Color(0xFF1E293B),
            child: Text(
              statusMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),

          // Main 2D Village Game Arena
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;

                return Stack(
                  children: [
                    // Sky & Village Green Background
                    Container(
                      width: w,
                      height: h,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF38BDF8),
                            Color(0xFFBAE6FD),
                            Color(0xFF4ADE80),
                            Color(0xFF15803D),
                          ],
                          stops: [0.0, 0.28, 0.28, 1.0],
                        ),
                      ),
                    ),

                    // Moving Clouds
                    ..._clouds.map(
                      (c) => Positioned(
                        left: c.x * w,
                        top: c.y * h,
                        child: Icon(
                          Icons.cloud,
                          size: c.size,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ),

                    // Village Dirt Path (Trapezoid look via CustomPainter)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _VillagePathPainter(scroll: _roadScroll),
                      ),
                    ),

                    // Obstacles & Noor Tokens
                    ..._items.map((item) {
                      final double progress =
                          ((item.y - 0.28) / 0.75).clamp(0.0, 1.2);
                      final double scale = 0.55 + progress * 0.75;
                      final double px = item.x * w - (24 * scale);
                      final double py = item.y * h - (24 * scale);

                      return Positioned(
                        left: px,
                        top: py,
                        child: Transform.scale(
                          scale: scale,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: item.isNoorToken
                                      ? const Color(0xFF14B8A6)
                                      : item.kind.color,
                                  shape: item.isNoorToken
                                      ? BoxShape.circle
                                      : BoxShape.roundedRectangle,
                                  borderRadius: item.isNoorToken
                                      ? null
                                      : BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.35),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  item.isNoorToken
                                      ? Icons.auto_awesome
                                      : item.kind.icon,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.65),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.isNoorToken ? 'নূর' : item.kind.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Player Character (10-11 yr village kid on Sirat path)
                    Positioned(
                      left: playerX * w - 28,
                      top: playerY * h - 34,
                      child: Transform.scale(
                        scale: isJumping ? 1.15 : 1.0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F766E),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.amberAccent,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.tealAccent.withOpacity(0.45),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.directions_run,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF042F2E),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'ঈমানদার (১০-১১ব.)',
                                style: TextStyle(
                                  color: Colors.amberAccent,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Start / Game Over Overlay
                    if (!isPlaying)
                      Container(
                        color: Colors.black.withOpacity(0.72),
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFF14B8A6),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isGameOver
                                      ? Icons.replay_circle_filled
                                      : Icons.mosque,
                                  size: 48,
                                  color: const Color(0xFF2DD4BF),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isGameOver
                                      ? 'যাত্রা থেমে গেছে—তওবা করে আবার শুরু করুন'
                                      : 'গ্রামীণ যাত্রা: সিরাতের পথে',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isGameOver
                                      ? 'অর্জিত নূর: $noorScore  |  সর্বোচ্চ নূর: $bestNoor'
                                      : '১০–১১ বছর বয়সে গ্রামের পথ থেকে যাত্রা শুরু। মিথ্যা, লোভ, অহংকার ও হিংসার বাধা এড়িয়ে নূর কুড়ান!',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13.5,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: _startNewGame,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0D9488),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: const Icon(Icons.play_arrow),
                                    label: Text(
                                      isGameOver
                                          ? 'আবার খেলুন'
                                          : 'গেম শুরু করুন',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          // Bottom Touch Controls
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF0F172A),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Listener(
                      onPointerDown: (_) => setState(() => moveLeft = true),
                      onPointerUp: (_) => setState(() => moveLeft = false),
                      onPointerCancel: (_) => setState(() => moveLeft = false),
                      child: _ControlButton(
                        icon: Icons.arrow_back,
                        label: 'বামে',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Listener(
                      onPointerDown: (_) => setState(() => moveRight = true),
                      onPointerUp: (_) => setState(() => moveRight = false),
                      onPointerCancel: (_) => setState(() => moveRight = false),
                      child: _ControlButton(
                        icon: Icons.arrow_forward,
                        label: 'ডানে',
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _triggerJump,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_upward),
                  label: const Text(
                    'লাফ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ControlButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _VillagePathPainter extends CustomPainter {
  final double scroll;

  _VillagePathPainter({required this.scroll});

  @override
  void paint(Canvas canvas, Size size) {
    final double horizonY = size.height * 0.28;
    final double bottomY = size.height;

    // Dirt road polygon
    final Path roadPath = Path()
      ..moveTo(size.width * 0.42, horizonY)
      ..lineTo(size.width * 0.58, horizonY)
      ..lineTo(size.width * 0.92, bottomY)
      ..lineTo(size.width * 0.08, bottomY)
      ..close();

    final Paint roadPaint = Paint()..color = const Color(0xFFD6B47C);
    canvas.drawPath(roadPath, roadPaint);

    // Animated dashed center line
    final Paint dashPaint = Paint()
      ..color = const Color(0xFFFEF3C7)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 6; i++) {
      final double t = ((i / 6.0) + scroll) % 1.0;
      final double y1 = horizonY + t * (bottomY - horizonY);
      final double y2 = horizonY + ((t + 0.07).clamp(0.0, 1.0)) * (bottomY - horizonY);
      final double x1 = size.width * 0.5;
      final double x2 = size.width * 0.5;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), dashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VillagePathPainter oldDelegate) {
    return oldDelegate.scroll != scroll;
  }
}
