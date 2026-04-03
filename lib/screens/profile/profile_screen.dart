import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String name, role;
  const ProfileScreen({super.key, required this.name, required this.role});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _best = 0, _coins = 0, _games = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = StorageService();
    final b = await s.getBestScore();
    final c = await s.getTotalCoins();
    final g = await s.getGamesPlayed();
    if (mounted) setState(() { _best = b; _coins = c; _games = g; });
  }

  String get _roleLabel {
    switch (widget.role) {
      case 'gamer': return '🎮 Геймер';
      case 'pro': return '⚡ Про';
      default: return '🎓 Студент';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('ПРОФИЛЬ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Avatar card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D2137), Color(0xFF1565C0)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24)),
            child: Column(children: [
              Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF5C518),
                  boxShadow: [BoxShadow(color: const Color(0xFFF5C518).withOpacity(0.35), blurRadius: 20, spreadRadius: 4)],
                ),
                child: Center(child: Text(
                  widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFF0A1628)))),
              ),
              const SizedBox(height: 14),
              Text(widget.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24)),
                child: Text(_roleLabel, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ]),
          ).animate().fadeIn().slideY(begin: -0.15),

          const SizedBox(height: 20),

          // Stats
          Row(children: [
            _Stat('🏅', 'Рекорд', '$_best'),
            const SizedBox(width: 10),
            _Stat('🪙', 'Монеты', '$_coins'),
            const SizedBox(width: 10),
            _Stat('🎮', 'Игр', '$_games'),
          ]).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 24),

          // KZ info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF162033),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.2))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('🇰🇿  О Taraz Runner',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 10),
              Text(
                'Игра создана студентами ЖИИС (Жамбылский инновационно-технологический колледж) в Таразе, Казахстан.\n\n'
                'Тараз — один из древнейших городов Казахстана (2000+ лет), расположен на Великом Шёлковом пути.\n\n'
                'Собирай тенге 🪙, прыгай через препятствия и беги к победе!',
                style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13, height: 1.6)),
            ]),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 20),

          // Logout
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await StorageService().clearUser();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Выйти из аккаунта', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: Border.all(color: Colors.red.withOpacity(0.3)).top,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            ),
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 8),
          Text('v1.0.0 • ЖИИС • Тараз, Казахстан',
            style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 11)),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String e, l, v;
  const _Stat(this.e, this.l, this.v);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF162033),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.12))),
      child: Column(children: [
        Text(e, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(v, style: const TextStyle(color: Color(0xFF00AEEF), fontSize: 20, fontWeight: FontWeight.w900)),
        Text(l, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
      ]),
    ),
  );
}
