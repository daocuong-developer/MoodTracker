import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/emotion.dart';
import 'add_emotion_page.dart';
import 'emotion_history_page.dart';

class HomePage extends StatefulWidget {
  final String userId;
  final String displayName;

  const HomePage({super.key, required this.userId, required this.displayName});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Emotion> _emotions = [];
  String displayName = 'Tên người dùng';

  @override
  void initState() {
    super.initState();
    _loadEmotions();
    _loadDisplayName();
  }

  Future<void> _loadEmotions() async {
    final db = DatabaseHelper();
    final emotions = await db.getEmotionsByUser(widget.userId);
    setState(() {
      _emotions = emotions.take(5).toList();
    });
  }

  Future<void> _loadDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      displayName = prefs.getString('displayName') ?? 'Tên người dùng';
    });
  }

  void _navigateToAddEmotion() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEmotionPage(userId: widget.userId),
      ),
    );
    _loadEmotions();
  }

  void _navigateToHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmotionHistoryPage(userId: widget.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang chủ'),
        backgroundColor: isDark ? Colors.black : Colors.pink.shade100,
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chào bạn, $displayName 👋',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Hôm nay bạn cảm thấy thế nào?',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.pink, size: 30),
                  onPressed: _navigateToAddEmotion,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _emotions.isEmpty
                ? const Expanded(
              child: Center(child: Text('Bạn chưa lưu cảm xúc nào 📝')),
            )
                : Expanded(
              child: ListView.separated(
                itemCount: _emotions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final emotion = _emotions[index];
                  final date = DateFormat('dd/MM/yyyy').format(DateTime.parse(emotion.date));

                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.pink.shade100,
                        child: Text(
                          emotion.icon ?? '🙂',
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      title: Text(
                        emotion.title ?? '(Không có tiêu đề)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(date),
                      trailing: emotion.isFavorite
                          ? const Icon(Icons.star, color: Colors.amber)
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _navigateToHistory,
                icon: const Icon(Icons.history),
                label: const Text('Xem lịch sử đầy đủ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink.shade300,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
