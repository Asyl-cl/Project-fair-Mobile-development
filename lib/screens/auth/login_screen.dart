import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';
import '../menu/main_menu_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _obscure = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 600));
    // Simple local auth check
    final user = await StorageService().getUser();
    if (!mounted) return;
    if (user != null && user['email'] == _emailCtrl.text.trim()) {
      Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => MainMenuScreen(name: user['name']!, role: user['role']!)));
    } else if (_emailCtrl.text.contains('@') && _passCtrl.text.length >= 6) {
      // Auto-create on first login (demo behaviour)
      final name = _emailCtrl.text.split('@').first;
      await StorageService().saveUser(name, _emailCtrl.text.trim(), 'student');
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => MainMenuScreen(name: name, role: 'student')));
    } else {
      setState(() { _loading = false; _error = 'Неверный email или пароль'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),

                // Logo
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00AEEF), Color(0xFFF5C518)],
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                          ),
                          boxShadow: [BoxShadow(color: const Color(0xFF00AEEF).withOpacity(0.4), blurRadius: 20)],
                        ),
                        child: const Center(child: Text('🏃', style: TextStyle(fontSize: 44))),
                      ),
                      const SizedBox(height: 14),
                      ShaderMask(
                        shaderCallback: (b) => const LinearGradient(
                          colors: [Color(0xFF00AEEF), Color(0xFFF5C518)],
                        ).createShader(b),
                        child: const Text('TARAZ RUNNER',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
                              color: Colors.white, letterSpacing: 3)),
                      ),
                      const SizedBox(height: 4),
                      Text('Войди и начни бежать!',
                        style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13)),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2),

                const SizedBox(height: 44),

                // Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF162033),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      _field(controller: _emailCtrl, label: 'Email',
                        icon: Icons.email_outlined, keyboard: TextInputType.emailAddress,
                        validator: (v) => !v!.contains('@') ? 'Введите корректный email' : null),
                      const SizedBox(height: 14),
                      _field(
                        controller: _passCtrl, label: 'Пароль',
                        icon: Icons.lock_outline, obscure: _obscure,
                        validator: (v) => v!.length < 6 ? 'Мин. 6 символов' : null,
                        suffix: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF00AEEF), size: 20),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10)),
                          child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13),
                            textAlign: TextAlign.center),
                        ),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity, height: 52,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00AEEF),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: _loading
                            ? const SizedBox(height: 22, width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('ВОЙТИ',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () async {
                          await StorageService().saveUser('Демо игрок', 'demo@taraz.kz', 'student');
                          if (!mounted) return;
                          Navigator.pushReplacement(context, MaterialPageRoute(
                              builder: (_) => const MainMenuScreen(name: 'Демо игрок', role: 'student')));
                        },
                        child: Text('Войти как гость (демо)',
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13)),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Нет аккаунта?  ',
                      style: TextStyle(color: Colors.white.withOpacity(0.45))),
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      child: const Text('Регистрация',
                        style: TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w700)),
                    ),
                  ],
                ).animate().fadeIn(delay: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
    bool obscure = false,
    String? Function(String?)? validator,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        prefixIcon: Icon(icon, color: const Color(0xFF00AEEF), size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFF0D1B2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF00AEEF).withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00AEEF), width: 2),
        ),
      ),
      validator: validator,
    );
  }
}
