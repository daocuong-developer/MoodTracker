class Suggestion {
  final int? suggestionId;
  final int typeId;
  final String? quote;
  final String? songName;
  final String? songLink;

  Suggestion({
    this.suggestionId,
    required this.typeId,
    this.quote,
    this.songName,
    this.songLink,
  });

  Map<String, dynamic> toMap() {
    return {
      'SuggestionId': suggestionId,
      'TypeId': typeId,
      'Quote': quote,
      'SongName': songName,
      'SongLink': songLink,
    };
  }

  factory Suggestion.fromMap(Map<String, dynamic> map) {
    return Suggestion(
      suggestionId: map['SuggestionId'],
      typeId: map['TypeId'],
      quote: map['Quote'],
      songName: map['SongName'],
      songLink: map['SongLink'],
    );
  }
}
