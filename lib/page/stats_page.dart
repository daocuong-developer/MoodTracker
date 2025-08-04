import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class StatsPage extends StatefulWidget {
  final String userId;

  const StatsPage({super.key, required this.userId});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int _totalEmotions = 0;
  int _favoriteEmotions = 0;
  int _distinctDays = 0;
  String _mostUsedEmotion = '';
  String _mostUsedIcon = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final db = DatabaseHelper();
    final total = await db.countTotalEmotions(widget.userId);
    final favorites = await db.countFavoriteEmotions(widget.userId);
    final days = await db.countDistinctEmotionDays(widget.userId);
    final mostUsed = await db.getMostUsedEmotionType(widget.userId);

    setState(() {
      _totalEmotions = total;
      _favoriteEmotions = favorites;
      _distinctDays = days;
      _mostUsedEmotion = mostUsed?['Name'] ?? 'Không có';
      _mostUsedIcon = mostUsed?['Icon'] ?? '❓';
    });
  }

  Widget _buildStatCard(String title, String value, IconData icon, {Color? color}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 4,
      color: isDark ? Colors.grey[850] : Colors.white,
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.pink),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge,
        ),
        trailing: Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê cảm xúc'),
        backgroundColor: isDark ? Colors.grey[900] : Colors.pink.shade100,
        elevation: 0,
      ),
      backgroundColor: isDark ? Colors.black : const Color(0xFFFFF8FB),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildStatCard('Tổng số cảm xúc đã ghi', '$_totalEmotions', Icons.edit_note),
            _buildStatCard('Cảm xúc đã ghim', '$_favoriteEmotions', Icons.star, color: Colors.amber),
            _buildStatCard('Số ngày bạn đã ghi nhật ký', '$_distinctDays', Icons.calendar_month),
            _buildStatCard(
              'Cảm xúc bạn dùng nhiều nhất',
              '$_mostUsedIcon $_mostUsedEmotion',
              Icons.emoji_emotions,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}
