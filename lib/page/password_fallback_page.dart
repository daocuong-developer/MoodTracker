import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_app_page.dart';
import '../db/database_helper.dart';

class PasswordFallbackPage extends StatefulWidget {
  const PasswordFallbackPage({super.key});

  @override
  State<PasswordFallbackPage> createState() => _PasswordFallbackPageState();
}

class _PasswordFallbackPageState extends State<PasswordFallbackPage> {
  final _controller = TextEditingController();
  String _error = '';

  Future<void> _submit() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    final displayName = prefs.getString('displayName') ?? 'Người dùng';

    if (userId == null) return;

    final user = await DatabaseHelper().getUserById(userId);

    if (user != null && user.passwordHash == _controller.text) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainAppPage(userId: userId, displayName: displayName),
        ),
      );
    } else {
      setState(() {
        _error = 'Mật khẩu không đúng';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Xác thực'),
        backgroundColor: theme.appBarTheme.backgroundColor ?? Colors.pink.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vui lòng nhập mật khẩu để tiếp tục',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mật khẩu'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Xác nhận'),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
