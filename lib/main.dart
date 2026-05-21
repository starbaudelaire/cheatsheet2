import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'views/login_page.dart';
import 'views/main_navigation_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Database Lokal Hive buat nyimpen data makanan favorit
  await Hive.initFlutter();
  await Hive.openBox('food_favorites');

  // Ambil data session login dari SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  bool isLogin = prefs.getBool('isLogin') ?? false;

  runApp(MyApp(isLogin: isLogin));
}

class MyApp extends StatelessWidget {
  final bool isLogin;
  const MyApp({super.key, required this.isLogin});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Makan Bang App',
      theme: ThemeData(primarySwatch: Colors.blueGrey, useMaterial3: true),
      // Auto-routing berdasarkan session status login user
      home: isLogin ? const MainNavigationPage() : const LoginPage(),
    );
  }
}