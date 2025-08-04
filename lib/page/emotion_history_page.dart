import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/emotion.dart';
import 'emotion_detail_page.dart';

class EmotionHistoryPage extends StatefulWidget {
  final String userId;

  const EmotionHistoryPage({super.key, required this.userId});

  @override
  State<EmotionHistoryPage> createState() => _EmotionHistoryPageState();
}

class _EmotionHistoryPageState extends State<EmotionHistoryPage> {
  List<Emotion> _emotions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEmotions();
  }

  Future<void> _loadEmotions() async {
    final emotions = await DatabaseHelper().getEmotionsByUser(widget.userId);
    setState(() {
      _emotions = emotions;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFFDF6F9),
      appBar: AppBar(
        title: const Text('Lịch sử cảm xúc'),
        backgroundColor: isDark ? Colors.grey[900] : Colors.pink.shade100,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _emotions.isEmpty
          ? const Center(child: Text('Bạn chưa ghi lại cảm xúc nào.'))
          : ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: _buildGroupedEmotions(),
      ),
    );
  }

  List<Widget> _buildGroupedEmotions() {
    Map<String, List<Emotion>> grouped = {};

    for (var emotion in _emotions) {
      final date = DateTime.parse(emotion.date);
      final formattedDay = DateFormat('dd/MM/yyyy').format(date);

      grouped.putIfAbsent(formattedDay, () => []).add(emotion);
    }

    final theme = Theme.of(context);

    return grouped.entries.map((entry) {
      final day = entry.key;
      final emotionsOfDay = entry.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 0, 6),
            child: Text(
              day,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...emotionsOfDay.map((emotion) {
            final formattedTime =
            DateFormat('HH:mm').format(DateTime.parse(emotion.date));

            return ListTile(
              leading: Text(
                emotion.icon ?? '🙂',
                style: const TextStyle(fontSize: 30),
              ),
              title: Text(
                emotion.title ?? '(Không có tiêu đề)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                formattedTime,
                style: theme.textTheme.bodySmall,
              ),
              trailing: emotion.isFavorite
                  ? const Icon(Icons.star, color: Colors.amber)
                  : null,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmotionDetailPage(emotion: emotion),
                  ),
                );
                _loadEmotions(); // cập nhật lại nếu có thay đổi
              },
            );
          }).toList(),
          const Divider(height: 1, thickness: 1),
        ],
      );
    }).toList();
  }
}
