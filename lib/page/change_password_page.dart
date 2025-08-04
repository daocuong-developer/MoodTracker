import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class ChangePasswordPage extends StatefulWidget {
  final String userId;

  const ChangePasswordPage({super.key, required this.userId});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final db = DatabaseHelper();
    final user = await db.getUserById(widget.userId);

    if (user == null) {
      _showMessage('Không tìm thấy người dùng!');
      return;
    }

    if (_currentPasswordController.text != user.passwordHash) {
      _showMessage('Mật khẩu hiện tại không đúng!');
      setState(() => _isLoading = false);
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showMessage('Mật khẩu mới không khớp!');
      setState(() => _isLoading = false);
      return;
    }

    await db.updateUserPassword(widget.userId, _newPasswordController.text);
    _showMessage('Đổi mật khẩu thành công!');
    setState(() => _isLoading = false);
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đổi mật khẩu')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _currentPasswordController,
                decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại'),
                obscureText: true,
                validator: (value) => value == null || value.isEmpty ? 'Nhập mật khẩu hiện tại' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _newPasswordController,
                decoration: const InputDecoration(labelText: 'Mật khẩu mới'),
                obscureText: true,
                validator: (value) => value == null || value.length < 4
                    ? 'Mật khẩu phải từ 4 ký tự'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPasswordController,
                decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu mới'),
                obscureText: true,
                validator: (value) => value != _newPasswordController.text
                    ? 'Mật khẩu không khớp'
                    : null,
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _changePassword,
                child: const Text('Xác nhận đổi mật khẩu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
