import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/storage_service.dart';
import 'auth/login_screen.dart';
import 'menu/main_menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    final user = await StorageService().getUser();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => user != null
            ? MainMenuScreen(name: user['name']!, role: user['role']!)
            : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: Stack(
        children: [
          // Stars
          ...List.generate(25, (i) => Positioned(
            left: (i * 57.3 + 30) % size.width,
            top: (i * 89.7 + 20) % (size.height * 0.75),
            child: Container(
              width: i % 4 == 0 ? 3 : 2,
              height: i % 4 == 0 ? 3 : 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.3 + (i % 5) * 0.12),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
              .fadeIn(delay: (i * 100).ms, duration: 600.ms)
              .then().fadeOut(duration: 600.ms),
          )),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo box
                Container(
                  width: 130, height: 130,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00AEEF), Color(0xFFF5C518)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF00AEEF).withOpacity(0.5), blurRadius: 30, spreadRadius: 5),
                    ],
                  ),
                  child: const Center(child: Text('🏃', style: TextStyle(fontSize: 64))),
                ).animate().scale(duration: 700.ms, curve: Curves.elasticOut).fadeIn(),

                const SizedBox(height: 28),

                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [Color(0xFF00AEEF), Color(0xFFF5C518)],
                  ).createShader(b),
                  child: const Text('TARAZ RUNNER',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900,
                        color: Colors.white, letterSpacing: 4)),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),

                const SizedBox(height: 6),
                Text('Жүгір • Секір • Жең!',
                  style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13),
                ).animate().fadeIn(delay: 450.ms),

                const SizedBox(height: 60),

                SizedBox(
                  width: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: const LinearProgressIndicator(
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation(Color(0xFFF5C518)),
                      minHeight: 4,
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms),

                const SizedBox(height: 14),
                Text('🇰🇿  ЖИИС • Тараз, Казахстан',
                  style: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 11, letterSpacing: 1),
                ).animate().fadeIn(delay: 900.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
