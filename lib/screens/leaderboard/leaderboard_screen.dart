import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';

class LeaderboardScreen extends StatefulWidget {
  final String myName;
  const LeaderboardScreen({super.key, required this.myName});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() { super.initState(); _future = StorageService().getLeaderboard(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: ShaderMask(
          shaderCallback: (b) => const LinearGradient(
            colors: [Color(0xFF00AEEF), Color(0xFFF5C518)]).createShader(b),
          child: const Text('🏆 РЕЙТИНГ',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900,
                letterSpacing: 2, fontSize: 18)),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (ctx, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF00AEEF)));
          final list = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (list.length >= 3) ...[
                _podium(list),
                const SizedBox(height: 24),
              ],
              Text('ВСЕ ИГРЫ', style: TextStyle(color: Colors.white.withOpacity(0.4),
                  fontSize: 11, letterSpacing: 2)),
              const SizedBox(height: 12),
              ...list.asMap().entries.map((e) {
                final i = e.key;
                final s = e.value;
                final isMe = s['name'] == widget.myName;
                return _Row(rank: i + 1, data: s, isMe: isMe)
                  .animate().fadeIn(delay: (70 * i).ms).slideX(begin: 0.2);
              }),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF162033),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.15))),
                child: Text('🇰🇿 Рейтинг обновляется после каждой игры.\nСоревнуйся с лучшими игроками ЖИИС!',
                  style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13, height: 1.5),
                  textAlign: TextAlign.center),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _podium(List<Map<String, dynamic>> list) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      _Pod(rank: 2, data: list[1], h: 80, color: Colors.grey.shade400),
      _Pod(rank: 1, data: list[0], h: 110, color: const Color(0xFFF5C518)),
      _Pod(rank: 3, data: list[2], h: 60, color: const Color(0xFFCD7F32)),
    ]);
  }
}

class _Pod extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> data;
  final double h;
  final Color color;
  const _Pod({required this.rank, required this.data, required this.h, required this.color});
  @override
  Widget build(BuildContext context) {
    const medals = ['🥇', '🥈', '🥉'];
    return Expanded(child: Column(children: [
      Text(medals[rank - 1], style: const TextStyle(fontSize: 28)),
      const SizedBox(height: 4),
      Text('${data['name']}', maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
      Text('${data['score']}', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 15)),
      const SizedBox(height: 4),
      Container(height: h,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          border: Border.all(color: color.withOpacity(0.4))),
        child: Center(child: Text('$rank',
          style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)))),
    ]));
  }
}

class _Row extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> data;
  final bool isMe;
  const _Row({required this.rank, required this.data, required this.isMe});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: isMe ? const Color(0xFF00AEEF).withOpacity(0.12) : const Color(0xFF162033),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: isMe
        ? const Color(0xFF00AEEF).withOpacity(0.45)
        : Colors.white.withOpacity(0.05))),
    child: Row(children: [
      SizedBox(width: 32,
        child: Text('#$rank', style: TextStyle(
          color: rank <= 3 ? const Color(0xFFF5C518) : Colors.white38,
          fontWeight: FontWeight.w800, fontSize: 14))),
      CircleAvatar(radius: 17, backgroundColor: const Color(0xFF00AEEF).withOpacity(0.25),
        child: Text('${data['name']}'[0].toUpperCase(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('${data['name']}', style: TextStyle(
            color: isMe ? const Color(0xFF00AEEF) : Colors.white,
            fontWeight: FontWeight.w700)),
          if (isMe) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF00AEEF).withOpacity(0.2),
                borderRadius: BorderRadius.circular(5)),
              child: const Text('ВЫ',
                style: TextStyle(color: Color(0xFF00AEEF), fontSize: 9, fontWeight: FontWeight.w900))),
          ],
        ]),
        Text('Уровень ${data['level']}  •  🪙 ${data['coins']}',
          style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 11)),
      ])),
      Text('${data['score']}',
        style: const TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w900, fontSize: 18)),
    ]),
  );
}
