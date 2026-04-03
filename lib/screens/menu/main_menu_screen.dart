import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';
import '../auth/login_screen.dart';
import '../game/game_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../shop/shop_screen.dart';
import '../profile/profile_screen.dart';
import '../how_to_play/how_to_play_screen.dart';

class MainMenuScreen extends StatefulWidget {
  final String name;
  final String role;
  const MainMenuScreen({super.key, required this.name, required this.role});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  int _best = 0;
  int _coins = 0;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _load();
  }

  Future<void> _load() async {
    final s = StorageService();
    final best = await s.getBestScore();
    final coins = await s.getTotalCoins();
    if (mounted) setState(() { _best = best; _coins = coins; });
  }

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: Stack(
        children: [
          // Grid bg
          CustomPaint(painter: _GridPainter(), child: const SizedBox.expand()),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  const SizedBox(height: 14),

                  // Top bar
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFF00AEEF).withOpacity(0.2),
                        child: Text(widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
                          style: const TextStyle(color: Color(0xFF00AEEF), fontWeight: FontWeight.w900, fontSize: 18)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(widget.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('🏅 Рекорд: $_best  •  🪙 $_coins',
                            style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 11)),
                        ]),
                      ),
                      IconButton(
                        icon: const Icon(Icons.person_outline, color: Colors.white54),
                        onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ProfileScreen(name: widget.name, role: widget.role)))
                          .then((_) => _load()),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Pulsing logo
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) => Container(
                      width: 140, height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(36),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00AEEF), Color(0xFFF5C518)],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        ),
                        boxShadow: [BoxShadow(
                          color: const Color(0xFF00AEEF).withOpacity(0.25 + _pulse.value * 0.3),
                          blurRadius: 20 + _pulse.value * 25,
                          spreadRadius: _pulse.value * 6,
                        )],
                      ),
                      child: const Center(child: Text('🏃', style: TextStyle(fontSize: 72))),
                    ),
                  ).animate().scale(duration: 600.ms, curve: Curves.elasticOut).fadeIn(),

                  const SizedBox(height: 22),

                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [Color(0xFF00AEEF), Color(0xFFF5C518)],
                    ).createShader(b),
                    child: const Text('TARAZ RUNNER',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900,
                          color: Colors.white, letterSpacing: 4)),
                  ).animate().fadeIn(delay: 150.ms),

                  const SizedBox(height: 4),
                  Text('Жүгір • Секір • Жең!',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                  ).animate().fadeIn(delay: 250.ms),

                  const Spacer(),

                  // PLAY
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) => GestureDetector(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => GameScreen(playerName: widget.name)))
                        .then((_) => _load()),
                      child: Container(
                        width: double.infinity, height: 68,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(colors: [Color(0xFF00AEEF), Color(0xFF0088CC)]),
                          boxShadow: [BoxShadow(
                            color: const Color(0xFF00AEEF).withOpacity(0.35 + _pulse.value * 0.2),
                            blurRadius: 14 + _pulse.value * 12,
                          )],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                            SizedBox(width: 6),
                            Text('ИГРАТЬ', style: TextStyle(
                              color: Colors.white, fontSize: 22,
                              fontWeight: FontWeight.w900, letterSpacing: 3)),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.3),

                  const SizedBox(height: 14),

                  // Secondary buttons
                  Row(
                    children: [
                      _Btn('🏆', 'Рейтинг', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => LeaderboardScreen(myName: widget.name)))
                        .then((_) => _load())),
                      const SizedBox(width: 10),
                      _Btn('🛍️', 'Магазин', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ShopScreen()))
                        .then((_) => _load())),
                      const SizedBox(width: 10),
                      _Btn('❓', 'Как играть', () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const HowToPlayScreen()))),
                    ],
                  ).animate().fadeIn(delay: 450.ms),

                  const SizedBox(height: 14),

                  // KZ strip
                  Container(height: 3,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00AEEF), Color(0xFFF5C518), Color(0xFF00AEEF)]),
                      borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 10),
                  Text('🇰🇿  ЖИИС • Тараз, Казахстан  🇰🇿',
                    style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 10, letterSpacing: 1)),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final String emoji, label;
  final VoidCallback onTap;
  const _Btn(this.emoji, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF162033),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.15)),
        ),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF00AEEF).withOpacity(0.04)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
