class Emotion {
  final int? emotionId;
  final String userId;
  final String date;
  final int emotionType;
  final String? title;
  final String? diary;
  final bool isFavorite;
  final String? icon; // được JOIN từ EmotionType

  Emotion({
    this.emotionId,
    required this.userId,
    required this.date,
    required this.emotionType,
    this.title,
    this.diary,
    this.isFavorite = false,
    this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'EmotionId': emotionId,
      'UserId': userId,
      'Date': date,
      'EmotionType': emotionType,
      'Title': title,
      'Diary': diary,
      'IsFavorite': isFavorite ? 1 : 0,
    };
  }

  factory Emotion.fromMap(Map<String, dynamic> map) {
    return Emotion(
      emotionId: map['EmotionId'],
      userId: map['UserId'],
      date: map['Date'],
      emotionType: map['EmotionType'],
      title: map['Title'],
      diary: map['Diary'],
      isFavorite: map['IsFavorite'] == 1,
      icon: map['Icon'], // icon từ JOIN
    );
  }
}
