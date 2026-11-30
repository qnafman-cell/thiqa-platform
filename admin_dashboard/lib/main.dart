
import 'package:flutter/material.dart';
import 'screens/admin_login_screen.dart';

void main() {
  runApp(const ThiqaAdminApp());
}

class ThiqaAdminApp extends StatelessWidget {
  const ThiqaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ثقة - لوحة المشرفين',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF173B57),
        ),
      ),
      home: const AdminLoginScreen(),
    );
  }
}
