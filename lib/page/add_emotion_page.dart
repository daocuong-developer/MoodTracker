import 'package:flutter/material.dart';
import '../models/emotion.dart';
import '../models/emotion_type.dart';
import '../db/database_helper.dart';

class AddEmotionPage extends StatefulWidget {
  final String userId;

  const AddEmotionPage({super.key, required this.userId});

  @override
  State<AddEmotionPage> createState() => _AddEmotionPageState();
}

class _AddEmotionPageState extends State<AddEmotionPage> {
  int? selectedEmotionTypeId;
  List<EmotionType> emotionTypes = [];

  final _titleController = TextEditingController();
  final _diaryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEmotionTypes();
  }

  Future<void> _loadEmotionTypes() async {
    final types = await DatabaseHelper().getEmotionTypes();
    setState(() {
      emotionTypes = types;
    });
  }

  Future<void> _saveEmotion() async {
    if (selectedEmotionTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn một cảm xúc.')),
      );
      return;
    }

    final newEmotion = Emotion(
      userId: widget.userId,
      date: DateTime.now().toIso8601String(),
      emotionType: selectedEmotionTypeId!,
      title: _titleController.text.trim(),
      diary: _diaryController.text.trim(),
    );

    await DatabaseHelper().insertEmotion(newEmotion);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Thêm cảm xúc')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('💖 Hôm nay bạn cảm thấy thế nào?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Emotion type selector
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: emotionTypes.map((type) {
                final isSelected = selectedEmotionTypeId == type.typeId;
                final bgColor = type.colorHex != null
                    ? Color(int.parse(type.colorHex.replaceFirst('#', '0xFF')))
                    : (isDark ? Colors.grey[800]! : Colors.grey[200]!);

                return GestureDetector(
                  onTap: () => setState(() => selectedEmotionTypeId = type.typeId),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: bgColor.withOpacity(isSelected ? 1.0 : 0.6),
                          border: Border.all(
                            color: isSelected ? Colors.pink : Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: Text(type.icon, style: const TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        type.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.pink : null,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Emotion entry form
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              color: isDark ? Colors.grey[850] : const Color(0xFFFFF3F8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📝 Tiêu đề', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: 'Viết ngắn gọn tiêu đề...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text('📔 Nhật ký hôm nay', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      height: 160,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _diaryController,
                        decoration: const InputDecoration(
                          hintText: 'Hãy viết những điều bạn muốn chia sẻ...',
                          border: InputBorder.none,
                        ),
                        maxLines: null,
                        expands: true,
                        keyboardType: TextInputType.multiline,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Icon(Icons.favorite_border, color: Colors.pink.shade300, size: 28),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveEmotion,
                icon: const Icon(Icons.check_circle),
                label: const Text('Lưu cảm xúc', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: Colors.pinkAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}