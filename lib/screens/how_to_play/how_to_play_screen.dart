import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      {'icon': '👆', 'title': 'Нажми — прыгни', 'desc': 'Коснись экрана чтобы прыгнуть через препятствие'},
      {'icon': '✌️', 'title': 'Двойной прыжок', 'desc': 'Нажми дважды для двойного прыжка (Double Jump!)'},
      {'icon': '🏛️', 'title': 'Избегай препятствий', 'desc': 'Кактусы, стены и юрты остановят твой бег'},
      {'icon': '🪙', 'title': 'Собирай тенге', 'desc': 'Монеты 🪙 дают +50 очков и копятся в магазине'},
      {'icon': '⚡', 'title': 'Уровни', 'desc': 'Каждые 1500м скорость растёт! Чем дальше — тем сложнее'},
      {'icon': '🏆', 'title': 'Рекорд', 'desc': 'Твой лучший счёт сохраняется в рейтинге'},
    ];

    final obstacles = [
      {'emoji': '🌵', 'name': 'Кактус', 'desc': 'Прыгни над ним!'},
      {'emoji': '🧱', 'name': 'Стена', 'desc': 'Высокий прыжок!'},
      {'emoji': '🏕️', 'name': 'Юрта', 'desc': 'Двойной прыжок!'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('❓ КАК ИГРАТЬ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Hero
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D2137), Color(0xFF00AEEF)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24)),
            child: Column(children: [
              const Text('🏃', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 10),
              const Text('TARAZ RUNNER', style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 3)),
              Text('Беги по улицам Тараза!',
                style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 13)),
            ]),
          ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),

          const SizedBox(height: 24),

          Text('УПРАВЛЕНИЕ', style: TextStyle(color: Colors.white.withOpacity(0.4),
              fontSize: 11, letterSpacing: 2)),
          const SizedBox(height: 12),

          ...steps.asMap().entries.map((e) {
            final i = e.key;
            final s = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF162033),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.12))),
              child: Row(children: [
                Text(s['icon']!, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s['title']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  Text(s['desc']!, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, height: 1.4)),
                ])),
              ]),
            ).animate().fadeIn(delay: (80 * i).ms).slideX(begin: 0.2);
          }),

          const SizedBox(height: 20),

          Text('ПРЕПЯТСТВИЯ', style: TextStyle(color: Colors.white.withOpacity(0.4),
              fontSize: 11, letterSpacing: 2)),
          const SizedBox(height: 12),

          Row(children: obstacles.map((o) => Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF162033),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.withOpacity(0.15))),
              child: Column(children: [
                Text(o['emoji']!, style: const TextStyle(fontSize: 34)),
                const SizedBox(height: 6),
                Text(o['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                Text(o['desc']!, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10),
                  textAlign: TextAlign.center),
              ]),
            ),
          )).toList()),

          const SizedBox(height: 24),

          // KZ Fun fact
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF5C518).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF5C518).withOpacity(0.2))),
            child: Row(children: [
              const Text('🏛️', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Знаешь ли ты?', style: TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Тараз стоит на Шёлковом пути уже более 2000 лет! '
                  'Беги как древний купец через исторический город!',
                  style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12, height: 1.4)),
              ])),
            ]),
          ).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 30),

          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00AEEF),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('ПОНЯТНО, ИГРАТЬ! 🏃',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1)),
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
