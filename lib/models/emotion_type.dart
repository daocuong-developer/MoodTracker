class EmotionType {
  final int typeId;
  final String name;
  final String icon;
  final String colorHex;

  EmotionType({
    required this.typeId,
    required this.name,
    required this.icon,
    required this.colorHex,
  });

  Map<String, dynamic> toMap() {
    return {
      'TypeId': typeId,
      'Name': name,
      'Icon': icon,
      'ColorHex': colorHex,
    };
  }

  factory EmotionType.fromMap(Map<String, dynamic> map) {
    return EmotionType(
      typeId: map['TypeId'],
      name: map['Name'],
      icon: map['Icon'],
      colorHex: map['ColorHex'],
    );
  }
}
