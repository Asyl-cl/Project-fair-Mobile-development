import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';
import '../menu/main_menu_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String _role = 'student';

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    await StorageService().saveUser(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _role);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => MainMenuScreen(name: _nameCtrl.text.trim(), role: _role)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('РЕГИСТРАЦИЯ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const Center(child: Text('🎮', style: TextStyle(fontSize: 54)))
                  .animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 6),
                Center(child: Text('Создай своего игрока',
                  style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13))),
                const SizedBox(height: 28),

                _box(children: [
                  _f(_nameCtrl, 'Имя игрока', Icons.person_outline,
                    validator: (v) => v!.isEmpty ? 'Введите имя' : null),
                  const SizedBox(height: 14),
                  _f(_emailCtrl, 'Email', Icons.email_outlined,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) => !v!.contains('@') ? 'Некорректный email' : null),
                  const SizedBox(height: 14),
                  _f(_passCtrl, 'Пароль', Icons.lock_outline, obscure: true,
                    validator: (v) => v!.length < 6 ? 'Мин. 6 символов' : null),
                  const SizedBox(height: 14),
                  _f(_confirmCtrl, 'Подтвердите пароль', Icons.lock_outline, obscure: true,
                    validator: (v) => v != _passCtrl.text ? 'Пароли не совпадают' : null),

                  const SizedBox(height: 18),
                  Text('Выбери роль:', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _roleBtn('student', '🎓', 'Студент'),
                      const SizedBox(width: 8),
                      _roleBtn('gamer', '🎮', 'Геймер'),
                      const SizedBox(width: 8),
                      _roleBtn('pro', '⚡', 'Про'),
                    ],
                  ),

                  const SizedBox(height: 22),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00AEEF),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _loading
                        ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                        : const Text('СОЗДАТЬ АККАУНТ',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1)),
                    ),
                  ),
                ]).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _box({required List<Widget> children}) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFF162033),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF00AEEF).withOpacity(0.2)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );

  Widget _f(TextEditingController c, String label, IconData icon,
      {TextInputType? keyboard, bool obscure = false, String? Function(String?)? validator}) {
    return TextFormField(
      controller: c, obscureText: obscure, keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.45)),
        prefixIcon: Icon(icon, color: const Color(0xFF00AEEF), size: 20),
        filled: true, fillColor: const Color(0xFF0D1B2A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF00AEEF).withOpacity(0.2))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00AEEF), width: 2)),
      ),
      validator: validator,
    );
  }

  Widget _roleBtn(String id, String emoji, String label) {
    final sel = _role == id;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? const Color(0xFF00AEEF).withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: sel ? const Color(0xFF00AEEF) : Colors.white24),
          ),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            Text(label, style: TextStyle(
              color: sel ? const Color(0xFF00AEEF) : Colors.white38, fontSize: 11,
              fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
