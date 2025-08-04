import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart'; // ✅ import thêm dòng này
import '../models/emotion.dart';
import '../db/database_helper.dart';
import '../models/suggestion.dart';

class EmotionDetailPage extends StatefulWidget {
  final Emotion emotion;

  const EmotionDetailPage({super.key, required this.emotion});

  @override
  State<EmotionDetailPage> createState() => _EmotionDetailPageState();
}

class _EmotionDetailPageState extends State<EmotionDetailPage> {
  late bool _isFavorite;
  List<Suggestion> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.emotion.isFavorite;
    _loadSuggestions();
  }

  Future<void> _toggleFavorite() async {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    final updatedEmotion = Emotion(
      emotionId: widget.emotion.emotionId,
      userId: widget.emotion.userId,
      date: widget.emotion.date,
      emotionType: widget.emotion.emotionType,
      title: widget.emotion.title,
      diary: widget.emotion.diary,
      isFavorite: _isFavorite,
      icon: widget.emotion.icon,
    );

    await DatabaseHelper().updateEmotionFavorite(updatedEmotion);
    Navigator.pop(context, true); // 👈 quay về và báo cần refresh
  }

  Future<void> _loadSuggestions() async {
    final suggestions = await DatabaseHelper().getSuggestionsByType(
      widget.emotion.emotionType,
    );
    setState(() {
      _suggestions = suggestions;
    });
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication,);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yyyy – HH:mm')
        .format(DateTime.parse(widget.emotion.date));
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết cảm xúc'),
        backgroundColor: isDark ? Colors.grey[900] : Colors.pink.shade100,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.star : Icons.star_border,
              color: _isFavorite ? Colors.amber : Colors.grey,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  widget.emotion.icon ?? '🙂',
                  style: const TextStyle(fontSize: 64),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.emotion.title ?? '(Không có tiêu đề)',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formattedDate,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              const Text(
                'Nhật ký:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(widget.emotion.diary ?? '(Không có nội dung)'),

              if (_suggestions.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  '💡 Gợi ý hôm nay:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._suggestions.map((s) {
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (s.quote != null && s.quote!.isNotEmpty)
                            Text('📜 ${s.quote!}',
                                style: const TextStyle(
                                    fontStyle: FontStyle.italic)),
                          if (s.songName != null && s.songName!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('🎵 ${s.songName!}'),
                            if (s.songLink != null && s.songLink!.isNotEmpty)
                              GestureDetector(
                                onTap: () => _launchUrl(s.songLink!), // ✅ Gọi hàm mở link
                                child: Text(
                                  s.songLink!,
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
