import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';

class ChangeDisplayNamePage extends StatefulWidget {
  final String userId;
  final String currentName;

  const ChangeDisplayNamePage({
    super.key,
    required this.userId,
    required this.currentName,
  });

  @override
  State<ChangeDisplayNamePage> createState() => _ChangeDisplayNamePageState();
}

class _ChangeDisplayNamePageState extends State<ChangeDisplayNamePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  Future<void> _saveNewName() async {
    if (!_formKey.currentState!.validate()) return;

    final newName = _nameController.text.trim();
    final db = DatabaseHelper();

    await db.updateDisplayName(widget.userId, newName);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('displayName', newName);

    if (context.mounted) {
      Navigator.pop(context, true); // Gửi `true` để biết đã cập nhật
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đổi tên hiển thị'),
        backgroundColor: isDark ? Colors.grey[900] : Colors.pink.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                'Nhập tên hiển thị mới:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Tên hiển thị mới',
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty ? 'Không được để trống' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saveNewName,
                icon: const Icon(Icons.save),
                label: const Text('Cập nhật'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
