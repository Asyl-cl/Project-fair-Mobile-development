import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';

// ─── Constants ──────────────────────────────────────────────────────────────
const double _kGravity = 1900.0;
const double _kJumpForce = -720.0;
const double _kGroundFrac = 0.78;
const double _kPlayerFrac = 0.15;
const double _kObsW = 36.0;
const double _kCoinR = 11.0;
const Color _kBlue = Color(0xFF00AEEF);
const Color _kGold = Color(0xFFF5C518);
const Color _kNavy = Color(0xFF0A1628);
const Color _kCard = Color(0xFF162033);

// ─── Data classes ────────────────────────────────────────────────────────────
class _Obs { double x; double h; String type; _Obs(this.x, this.h, this.type); }
class _Coin { double x; double y; bool hit = false; _Coin(this.x, this.y); }
class _Cloud { double x; double y; double spd; _Cloud(this.x, this.y, this.spd); }

enum GS { idle, playing, paused, dead }

// ─── Screen ──────────────────────────────────────────────────────────────────
class GameScreen extends StatefulWidget {
  final String playerName;
  const GameScreen({super.key, required this.playerName});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  Timer? _loop;
  double _sw = 400, _sh = 700;
  double get _gnd => _sh * _kGroundFrac;
  double get _px => _sw * _kPlayerFrac;

  // Player physics
  double _py = 0, _vy = 0;
  bool _onGnd = true;
  int _jumps = 0;

  // State
  GS _gs = GS.idle;
  int _score = 0, _coins = 0, _level = 1;
  double _speed = 270, _dist = 0;

  // Objects
  final List<_Obs> _obs = [];
  final List<_Coin> _cns = [];
  final List<_Cloud> _cls = [];
  final _rng = Random();

  double _nextObs = 2.0, _nextCoin = 1.8, _bgOff = 0;
  int _frame = 0;
  double _fTimer = 0;

  // Death flash
  double _flashAlpha = 0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      _cls.add(_Cloud(
        _rng.nextDouble() * 420,
        50 + _rng.nextDouble() * 130,
        35 + _rng.nextDouble() * 25,
      ));
    }
  }

  @override
  void dispose() { _loop?.cancel(); super.dispose(); }

  void _start() {
    _score = 0; _coins = 0; _level = 1; _speed = 270; _dist = 0;
    _py = 0; _vy = 0; _onGnd = true; _jumps = 0;
    _obs.clear(); _cns.clear();
    _nextObs = 2.0; _nextCoin = 1.8; _flashAlpha = 0;
    _gs = GS.playing;
    _loop?.cancel();
    _loop = Timer.periodic(const Duration(milliseconds: 16), _tick);
  }

  void _tick(Timer t) {
    if (_gs != GS.playing) return;
    setState(() {
      const dt = 0.016;

      // Score
      _score++;
      _dist += _speed * dt;
      _level = 1 + (_dist ~/ 1500);
      _speed = (270 + (_level - 1) * 45.0).clamp(270, 580);

      // BG
      _bgOff = (_bgOff + _speed * 0.25 * dt) % _sw;
      for (final c in _cls) { c.x -= c.spd * dt; if (c.x < -100) c.x = _sw + 60; }

      // Physics
      if (!_onGnd) {
        _vy += _kGravity * dt;
        _py += _vy * dt;
        if (_py >= 0) { _py = 0; _vy = 0; _onGnd = true; _jumps = 0; }
      }

      // Frame
      _fTimer += dt;
      if (_fTimer > 0.10) { _frame = (_frame + 1) % 4; _fTimer = 0; }

      // Spawn obstacle
      _nextObs -= dt;
      if (_nextObs <= 0) {
        final types = ['cactus', 'wall', 'yurt'];
        _obs.add(_Obs(_sw + 40, 42 + _rng.nextDouble() * 38, types[_rng.nextInt(3)]));
        _nextObs = (_rng.nextDouble() * 1.6 + 1.0 - (_level - 1) * 0.08).clamp(0.55, 2.8);
      }
      _nextCoin -= dt;
      if (_nextCoin <= 0) {
        final cy = _gnd - 22 - _rng.nextDouble() * 110;
        for (int i = 0; i < 3 + _rng.nextInt(3); i++) {
          _cns.add(_Coin(_sw + 30 + i * 32, cy));
        }
        _nextCoin = _rng.nextDouble() * 1.8 + 1.4;
      }

      for (final o in _obs) { o.x -= _speed * dt; }
      _obs.removeWhere((o) => o.x < -60);
      for (final c in _cns) { c.x -= _speed * dt; }
      _cns.removeWhere((c) => c.x < -30);

      // Hitboxes
      final pL = _px - 16, pR = _px + 16;
      final pT = _gnd + _py - 54, pB = _gnd + _py;

      // Coins
      for (final c in _cns) {
        if (!c.hit && c.x > pL - _kCoinR && c.x < pR + _kCoinR &&
            c.y > pT - _kCoinR && c.y < pB + _kCoinR) {
          c.hit = true; _coins++; _score += 50;
          HapticFeedback.lightImpact();
        }
      }
      _cns.removeWhere((c) => c.hit);

      // Obstacles
      for (final o in _obs) {
        if (pR > o.x - _kObsW / 2 + 5 && pL < o.x + _kObsW / 2 - 5 &&
            pB > _gnd - o.h) {
          _die(); return;
        }
      }
    });
  }

  void _jump() {
    if (_gs == GS.idle || _gs == GS.dead) { _start(); return; }
    if (_gs != GS.playing) return;
    if (_jumps < 2) {
      HapticFeedback.mediumImpact();
      _vy = _kJumpForce;
      _onGnd = false;
      _jumps++;
      setState(() {});
    }
  }

  void _die() {
    _loop?.cancel();
    _gs = GS.dead;
    _flashAlpha = 1.0;
    HapticFeedback.heavyImpact();
    StorageService().addScore(widget.playerName, _score, _level, _coins);
  }

  void _pause() {
    if (_gs == GS.playing) {
      _gs = GS.paused; _loop?.cancel();
    } else if (_gs == GS.paused) {
      _gs = GS.playing;
      _loop = Timer.periodic(const Duration(milliseconds: 16), _tick);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, con) {
      _sw = con.maxWidth; _sh = con.maxHeight;
      return Scaffold(
        backgroundColor: _kNavy,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _jump,
          child: Stack(children: [
            // Canvas
            CustomPaint(
              size: Size(_sw, _sh),
              painter: _Painter(
                sw: _sw, sh: _sh, gnd: _gnd, px: _px, py: _py,
                frame: _frame, onGnd: _onGnd,
                obs: _obs, cns: _cns, cls: _cls,
                bgOff: _bgOff, level: _level,
              ),
            ),

            // Flash on death
            if (_flashAlpha > 0)
              IgnorePointer(
                child: Container(color: Colors.red.withOpacity(_flashAlpha * 0.3)),
              ),

            // HUD
            if (_gs == GS.playing || _gs == GS.paused)
              Positioned(
                top: 0, left: 0, right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        _Hud('⭐', '$_score'),
                        const SizedBox(width: 8),
                        _Hud('🪙', '$_coins'),
                        const SizedBox(width: 8),
                        _Hud('⚡', 'Ур.$_level'),
                        const Spacer(),
                        GestureDetector(
                          onTap: _pause,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(10)),
                            child: Icon(
                              _gs == GS.paused ? Icons.play_arrow : Icons.pause,
                              color: Colors.white, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Idle
            if (_gs == GS.idle) _IdleOverlay(onTap: _jump),

            // Pause
            if (_gs == GS.paused) _PauseOverlay(onResume: _pause,
              onQuit: () => Navigator.pop(context)),

            // Dead
            if (_gs == GS.dead) _DeadOverlay(
              score: _score, coins: _coins, level: _level,
              name: widget.playerName,
              onRestart: _start,
              onQuit: () => Navigator.pop(context),
            ),
          ]),
        ),
      );
    });
  }
}

// ─── Painter ─────────────────────────────────────────────────────────────────
class _Painter extends CustomPainter {
  final double sw, sh, gnd, px, py, bgOff;
  final int frame, level;
  final bool onGnd;
  final List<_Obs> obs;
  final List<_Coin> cns;
  final List<_Cloud> cls;

  const _Painter({
    required this.sw, required this.sh, required this.gnd,
    required this.px, required this.py, required this.bgOff,
    required this.frame, required this.level, required this.onGnd,
    required this.obs, required this.cns, required this.cls,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Sky
    canvas.drawRect(Rect.fromLTWH(0, 0, sw, sh),
      Paint()..shader = LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: level <= 2
          ? [const Color(0xFF060E1C), const Color(0xFF0F2A45)]
          : level <= 4
          ? [const Color(0xFF120620), const Color(0xFF1E1040)]
          : [const Color(0xFF080808), const Color(0xFF200000)],
      ).createShader(Rect.fromLTWH(0, 0, sw, sh)));

    // Stars
    final sp = Paint()..color = Colors.white.withOpacity(0.55);
    final starPos = [
      [40.0,50.0],[110.0,30.0],[190.0,80.0],[290.0,45.0],[360.0,70.0],
      [70.0,130.0],[230.0,20.0],[330.0,110.0],[150.0,160.0],[380.0,40.0],
    ];
    for (final s in starPos) {
      canvas.drawCircle(Offset(s[0], s[1]), 1.4, sp);
    }

    // Moon
    canvas.drawCircle(Offset(sw - 60, 55), 22,
      Paint()..color = const Color(0xFFFFF8DC).withOpacity(0.9));
    canvas.drawCircle(Offset(sw - 50, 48), 18,
      Paint()..color = const Color(0xFF0A1628));

    // Clouds
    final cp = Paint()..color = Colors.white.withOpacity(0.09);
    for (final c in cls) {
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.x, c.y), width: 90, height: 28),
        const Radius.circular(18)), cp);
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.x + 18, c.y - 12), width: 55, height: 22),
        const Radius.circular(14)), cp);
    }

    // Buildings (Taraz skyline)
    _drawSkyline(canvas);

    // Ground
    canvas.drawRect(Rect.fromLTWH(0, gnd, sw, sh - gnd),
      Paint()..shader = LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [const Color(0xFF2A4A1A), const Color(0xFF182E0E)],
      ).createShader(Rect.fromLTWH(0, gnd, sw, sh - gnd)));

    canvas.drawLine(Offset(0, gnd), Offset(sw, gnd),
      Paint()..color = const Color(0xFF4CAF50)..strokeWidth = 3);

    // Ground dashes
    final dp = Paint()..color = const Color(0xFF3A6020)..strokeWidth = 2;
    for (double x = -(bgOff % 55); x < sw; x += 55) {
      canvas.drawLine(Offset(x, gnd + 10), Offset(x + 28, gnd + 10), dp);
    }

    // Obstacles
    for (final o in obs) {
      _drawObs(canvas, o);
    }

    // Coins
    for (final c in cns) {
      _drawCoin(canvas, c);
    }

    // Player
    _drawPlayer(canvas, px, gnd + py, frame, onGnd);
  }

  void _drawSkyline(Canvas canvas) {
    final bp = Paint()..color = const Color(0xFF101E30);
    final wp = Paint()..color = _kBlue.withOpacity(0.45);
    final ap = Paint()..color = _kGold.withOpacity(0.25);

    final buildings = [
      [20.0, 130.0, 48.0], [78.0, 190.0, 42.0], [130.0, 95.0, 58.0],
      [198.0, 210.0, 44.0], [252.0, 145.0, 52.0], [314.0, 170.0, 46.0],
      [370.0, 115.0, 62.0], [440.0, 155.0, 50.0],
    ];

    for (final b in buildings) {
      final x = (b[0] - bgOff * 0.28) % (sw + 120) - 60;
      final h = b[1], w = b[2], top = gnd - h;

      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, w, h), const Radius.circular(4)), bp);

      // Windows
      for (int r = 0; r < 5; r++) {
        for (int c = 0; c < 2; c++) {
          canvas.drawRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 6 + c * 17, top + 14 + r * 28, 11, 15),
            const Radius.circular(2)), wp);
        }
      }
      // Antenna on tall ones
      if (h > 160) {
        canvas.drawRect(Rect.fromLTWH(x + w / 2 - 2, top - 18, 4, 18), ap);
        canvas.drawCircle(Offset(x + w / 2, top - 20), 4, ap);
      }
    }
  }

  void _drawObs(Canvas canvas, _Obs obs) {
    final x = obs.x, h = obs.h, top = gnd - h;
    switch (obs.type) {
      case 'cactus':
        final p = Paint()..color = const Color(0xFF27AE60);
        // trunk
        canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, top + h / 2), width: 16, height: h),
          const Radius.circular(5)), p);
        // arms
        canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x - 15, top + h * 0.38), width: 12, height: 10),
          const Radius.circular(4)), p);
        canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x + 15, top + h * 0.55), width: 12, height: 10),
          const Radius.circular(4)), p);
        break;

      case 'wall':
        final wp = Paint()..color = const Color(0xFF795548);
        final rows = (h / 18).ceil();
        for (int r = 0; r < rows; r++) {
          final ry = gnd - r * 18 - 18;
          final off = r % 2 == 0 ? 0.0 : 10.0;
          for (int c = 0; c < 2; c++) {
            canvas.drawRRect(RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 22 + c * 23 + off, ry, 21, 16),
              const Radius.circular(2)), wp);
          }
        }
        break;

      case 'yurt':
        // Yurt = traditional Kazakh dwelling 🏕️
        final yp = Paint()..color = _kGold;
        final db = Paint()..color = const Color(0xFF8B4513);
        // dome
        final path = Path()
          ..moveTo(x - _kObsW / 2, gnd)
          ..lineTo(x - _kObsW / 2, gnd - h * 0.5)
          ..quadraticBezierTo(x, gnd - h, x + _kObsW / 2, gnd - h * 0.5)
          ..lineTo(x + _kObsW / 2, gnd)
          ..close();
        canvas.drawPath(path, yp);
        // base band
        canvas.drawRect(
          Rect.fromLTWH(x - _kObsW / 2, gnd - h * 0.48, _kObsW, h * 0.22),
          Paint()..color = _kGold.withOpacity(0.7));
        // door
        canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, gnd - h * 0.16), width: 10, height: 18),
          const Radius.circular(5)), db);
        // ornament
        canvas.drawCircle(Offset(x, gnd - h + 10), 5,
          Paint()..color = const Color(0xFFE0A800));
        break;
    }
  }

  void _drawCoin(Canvas canvas, _Coin c) {
    canvas.drawCircle(Offset(c.x, c.y), _kCoinR, Paint()..color = _kGold);
    canvas.drawCircle(Offset(c.x - 2, c.y - 2), _kCoinR * 0.52,
      Paint()..color = const Color(0xFFFFE566));
    final tp = TextPainter(
      text: const TextSpan(text: '₸',
        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
      textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(c.x - tp.width / 2, c.y - tp.height / 2));
  }

  void _drawPlayer(Canvas canvas, double x, double groundY, int fr, bool onGround) {
    // Shadow
    canvas.drawOval(Rect.fromCenter(center: Offset(x, groundY + 4), width: 32, height: 7),
      Paint()..color = Colors.black.withOpacity(0.25));

    final leg = onGround ? sin(fr * pi / 2) * 14 : 0.0;

    // Legs
    for (int i = 0; i < 2; i++) {
      final lx = x + (i == 0 ? leg : -leg) * 0.35;
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(lx, groundY - 11), width: 9, height: 20),
        const Radius.circular(4)), Paint()..color = const Color(0xFF1A3A6B));
      // shoe
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(lx - 7, groundY - 4, 14, 6), const Radius.circular(3)),
        Paint()..color = Colors.white);
    }

    // Body (kz blue jacket)
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, groundY - 31), width: 28, height: 24),
      const Radius.circular(7)), Paint()..color = _kBlue);

    // Gold stripe
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, groundY - 31), width: 5, height: 20),
      const Radius.circular(3)), Paint()..color = _kGold);

    // Arms
    final arm = onGround ? -leg * 0.45 : 0.0;
    for (int i = 0; i < 2; i++) {
      final ax = x + (i == 0 ? -17 + arm : 17 - arm);
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(ax, groundY - 34), width: 7, height: 14),
        const Radius.circular(4)), Paint()..color = _kBlue);
    }

    // Head
    canvas.drawCircle(Offset(x, groundY - 49), 13, Paint()..color = const Color(0xFFFFD5A8));

    // Hair
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(x - 13, groundY - 62, 26, 10), const Radius.circular(9)),
      Paint()..color = const Color(0xFF2C1810));

    // Eyes
    canvas.drawCircle(Offset(x - 4, groundY - 49), 2.2, Paint()..color = const Color(0xFF2C1810));
    canvas.drawCircle(Offset(x + 4, groundY - 49), 2.2, Paint()..color = const Color(0xFF2C1810));

    // Smile
    final sm = Path()
      ..moveTo(x - 4, groundY - 45)
      ..quadraticBezierTo(x, groundY - 42, x + 4, groundY - 45);
    canvas.drawPath(sm, Paint()
      ..color = const Color(0xFF8B4513)
      ..strokeWidth = 1.5 ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_) => true;
}

// ─── Overlays ────────────────────────────────────────────────────────────────
class _Hud extends StatelessWidget {
  final String icon, val;
  const _Hud(this.icon, this.val);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.black54, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white12)),
    child: Text('$icon $val',
      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
  );
}

class _IdleOverlay extends StatelessWidget {
  final VoidCallback onTap;
  const _IdleOverlay({required this.onTap});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🏃', style: TextStyle(fontSize: 80))
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: -18, duration: 700.ms, curve: Curves.easeInOut),
      const SizedBox(height: 22),
      ShaderMask(
        shaderCallback: (b) => const LinearGradient(colors: [_kBlue, _kGold]).createShader(b),
        child: const Text('TARAZ RUNNER',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 3)),
      ),
      const SizedBox(height: 6),
      Text('🇰🇿 Тараз • Казахстан • ЖИИС',
        style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12)),
      const SizedBox(height: 36),
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_kBlue, Color(0xFF0088CC)]),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: _kBlue.withOpacity(0.5), blurRadius: 20)],
          ),
          child: const Text('НАЖМИ ЧТОБЫ НАЧАТЬ',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900,
                fontSize: 14, letterSpacing: 1)),
        ),
      ).animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(begin: const Offset(0.97, 0.97), end: const Offset(1.03, 1.03), duration: 900.ms),
      const SizedBox(height: 16),
      Text('✌️  Двойной прыжок доступен!',
        style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 12)),
    ]),
  );
}

class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume, onQuit;
  const _PauseOverlay({required this.onResume, required this.onQuit});
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.black.withOpacity(0.75),
    child: Center(
      child: Container(
        margin: const EdgeInsets.all(44),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: _kCard, borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _kBlue.withOpacity(0.3))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('⏸', style: TextStyle(fontSize: 50)),
          const SizedBox(height: 6),
          const Text('ПАУЗА', style: TextStyle(color: Colors.white,
              fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 3)),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: onResume,
              style: ElevatedButton.styleFrom(backgroundColor: _kBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('▶  ПРОДОЛЖИТЬ',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            )),
          const SizedBox(height: 10),
          TextButton(onPressed: onQuit,
            child: Text('← В МЕНЮ', style: TextStyle(color: Colors.white.withOpacity(0.45)))),
        ]),
      ),
    ),
  );
}

class _DeadOverlay extends StatelessWidget {
  final int score, coins, level;
  final String name;
  final VoidCallback onRestart, onQuit;
  const _DeadOverlay({required this.score, required this.coins, required this.level,
    required this.name, required this.onRestart, required this.onQuit});
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.black.withOpacity(0.88),
    child: Center(
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: _kCard, borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _kBlue.withOpacity(0.3)),
          boxShadow: [BoxShadow(color: _kBlue.withOpacity(0.15), blurRadius: 30)]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('💀', style: TextStyle(fontSize: 60))
            .animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          const SizedBox(height: 6),
          const Text('ИГРА ОКОНЧЕНА',
            style: TextStyle(color: Colors.white, fontSize: 17,
                fontWeight: FontWeight.w900, letterSpacing: 2)),
          Text(name, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _SC('⭐', 'Очки', '$score'),
              _SC('🪙', 'Монеты', '$coins'),
              _SC('⚡', 'Уровень', '$level'),
            ]),
          ),
          const SizedBox(height: 22),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: onRestart,
              style: ElevatedButton.styleFrom(backgroundColor: _kBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('🔄  ИГРАТЬ СНОВА',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            )),
          const SizedBox(height: 8),
          TextButton(onPressed: onQuit,
            child: Text('← В МЕНЮ', style: TextStyle(color: Colors.white.withOpacity(0.4)))),
        ]),
      ),
    ),
  );
}

class _SC extends StatelessWidget {
  final String e, l, v;
  const _SC(this.e, this.l, this.v);
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(e, style: const TextStyle(fontSize: 22)),
    Text(v, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
    Text(l, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
  ]);
}
