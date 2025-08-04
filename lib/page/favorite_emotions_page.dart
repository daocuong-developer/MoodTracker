import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/emotion.dart';
import 'emotion_detail_page.dart';

class FavoriteEmotionsPage extends StatefulWidget {
  final String userId;

  const FavoriteEmotionsPage({super.key, required this.userId});

  @override
  State<FavoriteEmotionsPage> createState() => _FavoriteEmotionsPageState();
}

class _FavoriteEmotionsPageState extends State<FavoriteEmotionsPage> {
  List<Emotion> _emotions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteEmotions();
  }

  Future<void> _loadFavoriteEmotions() async {
    final emotions = await DatabaseHelper().getFavoriteEmotions(widget.userId);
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
        title: const Text('Cảm xúc đã ghim'),
        backgroundColor: isDark ? Colors.grey[900] : Colors.pink.shade100,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _emotions.isEmpty
          ? const Center(child: Text('Chưa có cảm xúc nào được ghim.'))
          : ListView.builder(
        itemCount: _emotions.length,
        itemBuilder: (context, index) {
          final emotion = _emotions[index];
          final formattedDate = DateFormat('dd/MM/yyyy – HH:mm')
              .format(DateTime.parse(emotion.date));

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmotionDetailPage(emotion: emotion),
                  ),
                );
                if (result == true) {
                  await _loadFavoriteEmotions();
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Biểu tượng cảm xúc trong khung tròn
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? Colors.grey[800] : Colors.pink.shade50,
                      ),
                      child: Text(
                        emotion.icon ?? '🙂',
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Nội dung cảm xúc
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            emotion.title ?? '(Không có tiêu đề)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formattedDate,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),

                    const Icon(Icons.star, color: Colors.amber),
                  ],
                ),
              ),
            ),
          );

        },
      ),
    );
  }
}
