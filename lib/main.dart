import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const TarazRunnerApp());
}

class TarazRunnerApp extends StatelessWidget {
  const TarazRunnerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taraz Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A1628),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00AEEF),
          secondary: Color(0xFFF5C518),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
