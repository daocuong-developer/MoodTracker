import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import 'user_info_page.dart';
import 'change_display_name_page.dart';
import 'change_password_page.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

class ProfilePage extends StatefulWidget {
  final String userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String displayName = 'Tên người dùng';
  String? avatarPath;

  @override
  void initState() {
    super.initState();
    _loadSavedAvatar();
    _loadDisplayName();
  }

  Future<void> _loadSavedAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      avatarPath = prefs.getString('avatarPath_${widget.userId}');
    });
  }

  Future<void> _loadDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      displayName = prefs.getString('displayName') ?? 'Người dùng';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('displayName');
    await prefs.remove('avatarPath_${widget.userId}');
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('avatarPath_${widget.userId}', picked.path);
      setState(() {
        avatarPath = picked.path;
      });
    }
  }

  void _navigateToInfo() async {
    final db = DatabaseHelper();
    final user = await db.getUserById(widget.userId);
    if (!context.mounted || user == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserInfoPage(user: user)),
    );
  }

  void _navigateToChangeName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('displayName') ?? '';
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeDisplayNamePage(
          userId: widget.userId,
          currentName: name,
        ),
      ),
    );
    if (result == true) _loadDisplayName();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Scaffold(
          backgroundColor: theme.colorScheme.background,
          appBar: AppBar(
            title: const Text('Tài khoản'),
            backgroundColor: isDark ? Colors.grey[900] : Colors.pink.shade100,
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: avatarPath != null
                        ? FileImage(File(avatarPath!))
                        : null,
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                    child: avatarPath == null
                        ? Icon(Icons.camera_alt,
                        size: 40, color: theme.iconTheme.color)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SwitchListTile(
                title: const Text('Chế độ tối'),
                secondary: const Icon(Icons.dark_mode),
                value: themeProvider.isDarkMode,
                onChanged: (value) => themeProvider.toggleTheme(value),
              ),
              const Divider(height: 30),
              _buildOptionTile(
                icon: Icons.info,
                title: 'Thông tin tài khoản',
                onTap: _navigateToInfo,
              ),
              _buildOptionTile(
                icon: Icons.edit,
                title: 'Đổi tên hiển thị',
                onTap: _navigateToChangeName,
              ),
              _buildOptionTile(
                icon: Icons.lock,
                title: 'Đổi mật khẩu',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ChangePasswordPage(userId: widget.userId),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Đăng xuất',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: _logout,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
