import 'package:flutter/material.dart';
import 'package:mood_tracker/page/password_fallback_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';
import 'login_page.dart';
import 'main_app_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _startFlow();
  }

  Future<void> _startFlow() async {
    await Future.delayed(const Duration(seconds: 2)); // Hiển thị splash 2s
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    final displayName = prefs.getString('displayName') ?? 'Người dùng';

    if (userId != null) {
      // Đã từng đăng nhập => kiểm tra xác thực sinh trắc học
      try {
        final canAuthenticate = await auth.canCheckBiometrics;
        if (canAuthenticate) {
          final authenticated = await auth.authenticate(
            localizedReason: 'Xác thực để mở ứng dụng',
            options: const AuthenticationOptions(biometricOnly: true),
          );

          if (authenticated) {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => MainAppPage(userId: userId, displayName: displayName),
              ),
            );
            return;
          }
        }
      } catch (e) {
        debugPrint('Lỗi xác thực: $e');
      }

      // Nếu không dùng vân tay được → fallback sang nhập mật khẩu
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PasswordFallbackPage()),
      );
    } else {
      // Chưa đăng nhập
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFFFF8FB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite, color: Colors.pink, size: 64),
            SizedBox(height: 20),
            Text(
              'Mood Tracker',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.pink,
              ),
            ),
            SizedBox(height: 12),
            CircularProgressIndicator(color: Colors.pink),
          ],
        ),
      ),
    );
  }
}

