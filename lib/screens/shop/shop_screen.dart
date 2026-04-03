import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _coins = 0;
  String _selected = 'default';
  final _store = StorageService();

  final List<Map<String, dynamic>> _skins = [
    {'id': 'default', 'name': 'Казахстанец', 'emoji': '🏃', 'price': 0, 'desc': 'Базовый'},
    {'id': 'batyr', 'name': 'Батыр', 'emoji': '⚔️', 'price': 200, 'desc': 'Казахский воин'},
    {'id': 'akyn', 'name': 'Ақын', 'emoji': '🎵', 'price': 300, 'desc': 'Поэт-певец'},
    {'id': 'biy', 'name': 'Би', 'emoji': '👴', 'price': 250, 'desc': 'Мудрый судья'},
    {'id': 'astronaut', 'name': 'Космонавт', 'emoji': '🚀', 'price': 500, 'desc': 'КазКосмос'},
    {'id': 'nomad', 'name': 'Кочевник', 'emoji': '🐴', 'price': 350, 'desc': 'Степной всадник'},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await _store.getTotalCoins();
    final s = await _store.getSelectedSkin();
    if (mounted) setState(() { _coins = c; _selected = s; });
  }

  Future<void> _buy(Map<String, dynamic> skin) async {
    if (skin['price'] == 0 || _coins >= skin['price']) {
      await _store.saveSkin(skin['id']);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✅ ${skin['name']} выбран!'),
        backgroundColor: const Color(0xFF00AEEF),
        duration: const Duration(seconds: 1),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('❌ Нужно ${skin['price']} монет!'),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 1),
      ));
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
        title: const Text('🛍️ МАГАЗИН',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF5C518).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF5C518).withOpacity(0.3))),
            child: Text('🪙 $_coins',
              style: const TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w800, fontSize: 14)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Скины персонажа',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, letterSpacing: 2)),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
              itemCount: _skins.length,
              itemBuilder: (ctx, i) {
                final skin = _skins[i];
                final isSel = _selected == skin['id'];
                return GestureDetector(
                  onTap: () => _buy(skin),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF162033),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSel ? const Color(0xFFF5C518) : const Color(0xFF00AEEF).withOpacity(0.15),
                        width: isSel ? 2 : 1),
                      boxShadow: isSel ? [BoxShadow(color: const Color(0xFFF5C518).withOpacity(0.2), blurRadius: 12)] : null,
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(skin['emoji'], style: const TextStyle(fontSize: 52)),
                      const SizedBox(height: 8),
                      Text(skin['name'],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                      Text(skin['desc'],
                        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
                      const SizedBox(height: 8),
                      if (isSel)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5C518).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20)),
                          child: const Text('✓ ВЫБРАН',
                            style: TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w800, fontSize: 11)))
                      else if (skin['price'] == 0)
                        const Text('БЕСПЛАТНО',
                          style: TextStyle(color: Color(0xFF00AEEF), fontWeight: FontWeight.w700, fontSize: 11))
                      else
                        Text('🪙 ${skin['price']}',
                          style: const TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                  ).animate().fadeIn(delay: (80 * i).ms).scale(begin: const Offset(0.9, 0.9)),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
