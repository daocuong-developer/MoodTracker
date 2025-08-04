import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/emotion_type.dart';
import '../models/emotion.dart';
import '../models/suggestion.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  static Database? _database;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // 1️⃣ Tạo database và các bảng
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mood_tracker.db');

    return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Users (
        UserId TEXT PRIMARY KEY,
        Email TEXT NOT NULL UNIQUE,
        PasswordHash TEXT NOT NULL,
        DisplayName TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE EmotionTypes (
        TypeId INTEGER PRIMARY KEY,
        Name TEXT NOT NULL,
        Icon TEXT NOT NULL,
        ColorHex TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Emotions (
        EmotionId INTEGER PRIMARY KEY AUTOINCREMENT,
        UserId TEXT NOT NULL,
        Date TEXT NOT NULL,
        EmotionType INTEGER NOT NULL,
        Title TEXT,
        Diary TEXT,
        IsFavorite INTEGER DEFAULT 0,
        FOREIGN KEY (UserId) REFERENCES Users(UserId),
        FOREIGN KEY (EmotionType) REFERENCES EmotionTypes(TypeId)
      )
    ''');

    await db.execute('''
      CREATE TABLE Suggestions (
        SuggestionId INTEGER PRIMARY KEY AUTOINCREMENT,
        TypeId INTEGER NOT NULL,
        Quote TEXT,
        SongName TEXT,
        SongLink TEXT,
        FOREIGN KEY (TypeId) REFERENCES EmotionTypes(TypeId)
      )
    ''');
  }

  // 2️⃣ USER
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('Users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'Users',
      where: 'Email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty ? User.fromMap(result.first) : null;
  }

  // 3️⃣ EMOTION TYPE
  Future<int> insertEmotionType(EmotionType type) async {
    final db = await database;
    return await db.insert('EmotionTypes', type.toMap());
  }

  Future<List<EmotionType>> getEmotionTypes() async {
    final db = await database;
    final result = await db.query('EmotionTypes');
    return result.map((e) => EmotionType.fromMap(e)).toList();
  }

  Future<void> insertSampleEmotionTypes() async {
    final db = await database;
    final List<EmotionType> sampleTypes = [
      EmotionType(typeId: 1, name: 'Vui', icon: '😊', colorHex: '#FFE066'),       // Vàng sáng
      EmotionType(typeId: 2, name: 'Buồn', icon: '😢', colorHex: '#A2D2FF'),     // Xanh nhạt
      EmotionType(typeId: 3, name: 'Giận dữ', icon: '😠', colorHex: '#FF6B6B'),  // Đỏ cam
      EmotionType(typeId: 4, name: 'Lo lắng', icon: '😰', colorHex: '#BDB2FF'),  // Tím nhạt
      EmotionType(typeId: 5, name: 'Bình yên', icon: '🕊️', colorHex: '#D0F4DE'), // Xanh lá nhạt
      EmotionType(typeId: 6, name: 'Hạnh phúc', icon: '😄', colorHex: '#FFD6A5'),// Cam nhẹ
      EmotionType(typeId: 7, name: 'Cô đơn', icon: '🥺', colorHex: '#B5EAEA'),   // Xanh xám
      EmotionType(typeId: 8, name: 'Tự hào', icon: '😌', colorHex: '#FDCB6E'),   // Vàng đậm
      EmotionType(typeId: 9, name: 'Thất vọng', icon: '😞', colorHex: '#CDB4DB'),// Tím pastel
      EmotionType(typeId: 10, name: 'Yêu đời', icon: '🥰', colorHex: '#FFC6FF'), // Hồng tím
      EmotionType(typeId: 11, name: 'Mệt mỏi', icon: '😫', colorHex: '#D3D3D3'), // Xám nhạt
      EmotionType(typeId: 12, name: 'Căng thẳng', icon: '😣', colorHex: '#FFB4A2'), // Cam hồng
      EmotionType(typeId: 13, name: 'Biết ơn', icon: '🙏', colorHex: '#B8F2E6'), // Xanh mint
      EmotionType(typeId: 14, name: 'Ngạc nhiên', icon: '😲', colorHex: '#F1FA8C'), // Vàng neon
      EmotionType(typeId: 15, name: 'Chán nản', icon: '😕', colorHex: '#ADB5BD'), // Xám tro
    ];

    for (final type in sampleTypes) {
      await db.insert(
        'EmotionTypes',
        type.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // 4️⃣ EMOTION
  Future<int> insertEmotion(Emotion emotion) async {
    final db = await database;
    return await db.insert('Emotions', emotion.toMap());
  }

  Future<List<Emotion>> getEmotionsByUser(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT Emotions.*, EmotionTypes.Icon
      FROM Emotions
      LEFT JOIN EmotionTypes ON Emotions.EmotionType = EmotionTypes.TypeId
      WHERE Emotions.UserId = ?
      ORDER BY Emotions.Date DESC
    ''', [userId]);

    return maps.map((map) => Emotion.fromMap(map)).toList();
  }



  // Future<List<Suggestion>> getSuggestionsByType(int typeId) async {
  //   final db = await database;
  //   final result = await db.query(
  //     'Suggestions',
  //     where: 'TypeId = ?',
  //     whereArgs: [typeId],
  //   );
  //   return result.map((e) => Suggestion.fromMap(e)).toList();
  // }

  Future<void> updateEmotionFavorite(Emotion emotion) async {
    final db = await database;
    await db.update(
      'Emotions',
      {'IsFavorite': emotion.isFavorite ? 1 : 0},
      where: 'EmotionId = ?',
      whereArgs: [emotion.emotionId],
    );
  }

  Future<void> updateEmotion(Emotion emotion) async {
    final db = await database;

    await db.update(
      'Emotions',
      emotion.toMap(),
      where: 'EmotionId = ?',
      whereArgs: [emotion.emotionId],
    );
  }

  Future<List<Emotion>> getFavoriteEmotions(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
    SELECT Emotions.*, EmotionTypes.Icon 
    FROM Emotions
    LEFT JOIN EmotionTypes ON Emotions.EmotionType = EmotionTypes.TypeId
    WHERE Emotions.UserId = ? AND Emotions.IsFavorite = 1
    ORDER BY Emotions.Date DESC
  ''', [userId]);

    return List.generate(maps.length, (i) => Emotion.fromMap(maps[i]));
  }

  // 1. Tổng số cảm xúc đã ghi
  Future<int> countTotalEmotions(String userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM Emotions WHERE UserId = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

// 2. Số lượng cảm xúc đã ghim
  Future<int> countFavoriteEmotions(String userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM Emotions WHERE UserId = ? AND IsFavorite = 1',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

// 3. Cảm xúc được dùng nhiều nhất
  Future<Map<String, dynamic>?> getMostUsedEmotionType(String userId) async {
    final db = await database;
    final result = await db.rawQuery('''
    SELECT E.EmotionType, ET.Name, ET.Icon, COUNT(E.EmotionType) AS UsageCount
    FROM Emotions E
    JOIN EmotionTypes ET ON E.EmotionType = ET.TypeId
    WHERE E.UserId = ?
    GROUP BY E.EmotionType
    ORDER BY UsageCount DESC
    LIMIT 1
  ''', [userId]);

    return result.isNotEmpty ? result.first : null;
  }

// 4. Đếm số ngày khác nhau đã ghi nhật ký
  Future<int> countDistinctEmotionDays(String userId) async {
    final db = await database;
    final result = await db.rawQuery('''
    SELECT COUNT(DISTINCT DATE(Date)) FROM Emotions WHERE UserId = ?
  ''', [userId]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Future<List<Map<String, dynamic>>> getEmotionTypeFrequency(String userId) async {
  //   final db = await database;
  //   final result = await db.rawQuery('''
  //   SELECT EmotionTypes.Name, EmotionTypes.Icon, COUNT(*) as count
  //   FROM Emotions
  //   JOIN EmotionTypes ON Emotions.EmotionType = EmotionTypes.TypeId
  //   WHERE Emotions.UserId = ?
  //   GROUP BY Emotions.EmotionType
  //   ORDER BY count DESC
  // ''', [userId]);
  //
  //   return result;
  // }



  Future<void> updateDisplayName(String userId, String newName) async {
    final db = await database;
    await db.update(
      'Users',
      {'DisplayName': newName},
      where: 'UserId = ?',
      whereArgs: [userId],
    );
  }

  Future<User?> getUserById(String userId) async {
    final db = await database;
    final result = await db.query(
      'Users',
      where: 'UserId = ?',
      whereArgs: [userId],
    );
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<void> updateUserPassword(String userId, String newPassword) async {
    final db = await database;
    await db.update(
      'Users',
      {'PasswordHash': newPassword},
      where: 'UserId = ?',
      whereArgs: [userId],
    );
  }

  // 5️⃣ SUGGESTION
  Future<int> insertSuggestion(Suggestion suggestion) async {
    final db = await database;
    return await db.insert('Suggestions', suggestion.toMap());
  }

  Future<List<Suggestion>> getSuggestionsByType(int typeId) async {
    final db = await database;
    final result = await db.query(
      'Suggestions',
      where: 'TypeId = ?',
      whereArgs: [typeId],
    );

    return result.map((e) => Suggestion.fromMap(e)).toList();
  }

  Future<void> insertSampleSuggestions() async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM Suggestions'));

    if (count == 0) {
      final suggestions = [
        Suggestion(
          typeId: 1, // Vui
          quote: 'Niềm vui là ánh sáng trong tâm hồn.',
          songName: 'Happy – Pharrell Williams',
          songLink: 'https://www.youtube.com/watch?v=ZbZSe6N_BXs',
        ),
        Suggestion(
          typeId: 2, // Buồn
          quote: 'Nỗi buồn rồi cũng sẽ qua, như mưa sẽ tạnh.',
          songName: 'Fix You – Coldplay',
          songLink: 'https://www.youtube.com/watch?v=k4V3Mo61fJM',
        ),
        Suggestion(
          typeId: 3, // Giận dữ
          quote: 'Giận dữ giống như một axit có thể gây hại cho vật chứa nó hơn là bất cứ thứ gì mà nó được đổ vào.',
          songName: 'Let It Be - The Beatles',
          songLink: 'https://www.youtube.com/watch?v=CGj85pVzRJs',
        ),
        Suggestion(
          typeId: 4, // Lo lắng
          quote: 'Lo lắng giống như ngồi trên ghế bập bênh. Nó cho bạn việc gì đó để làm, nhưng không đưa bạn đến đâu cả.',
          songName: 'Weightless - Marconi Union',
          songLink: 'https://www.youtube.com/watch?v=UfcAVejslrU',
        ),
        Suggestion(
          typeId: 5, // Bình yên
          quote: 'Bình yên không ở đâu xa, nó ở ngay trong lòng bạn.',
          songName: 'River Flows In You – Yiruma',
          songLink: 'https://www.youtube.com/watch?v=7maJOI3QMu0',
        ),
        Suggestion(
          typeId: 6, // Hạnh phúc
          quote: 'Bình yên không ở đâu xa, nó ở ngay trong lòng bạnHạnh phúc không phải là thứ có sẵn. Nó đến từ những hành động của chính bạn.',
          songName: 'Happy - Pharrell Williams',
          songLink: 'https://www.youtube.com/watch?v=ZbZSe6N_BXs',
        ),
        Suggestion(
          typeId: 7, // Cô đơn
          quote: 'Ngôn ngữ đã tạo ra từ "cô đơn" để diễn tả nỗi đau khi ở một mình. Và nó đã tạo ra từ "tĩnh lặng" để diễn tả vẻ huy hoàng khi ở một mình.',
          songName: 'Everybody Hurts - R.E.M.',
          songLink: 'https://www.youtube.com/watch?v=5rOiW_xY-kc',
        ),
        Suggestion(
          typeId: 8, // Tự hào
          quote: 'Thành công không phải là cuối cùng, thất bại không phải là chí mạng: chính lòng can đảm để tiếp tục mới là điều đáng giá.',
          songName: 'We Are the Champions - Queen',
          songLink: 'https://www.youtube.com/watch?v=04854XqcfCY',
        ),
        Suggestion(
          typeId: 9, // Thất vọng
          quote: 'Chúng ta phải chấp nhận nỗi thất vọng hữu hạn, nhưng không bao giờ được đánh mất hy vọng vô hạn.',
          songName: 'The Scientist - Coldplay',
          songLink: 'https://www.youtube.com/watch?v=RB-RcX5DS5A',
        ),
        Suggestion(
          typeId: 10, // Yêu đời
          quote: 'Hãy sống mỗi ngày như thể đó là ngày cuối cùng.',
          songName: 'Can’t Stop The Feeling! – Justin Timberlake',
          songLink: 'https://www.youtube.com/watch?v=ru0K8uYEZWw',
        ),
        Suggestion(
          typeId: 11, // Mệt mỏi
          quote: 'Nghỉ ngơi không phải là lười biếng; và đôi khi nằm trên cỏ dưới những gốc cây vào một ngày hè, lắng nghe tiếng nước chảy róc rách, hoặc ngắm những đám mây trôi trên bầu trời, hoàn toàn không phải là lãng phí thời gian.',
          songName: 'Come Away With Me - Norah Jones',
          songLink: 'https://www.youtube.com/watch?v=lbjZPFBD6JU',
        ),
        Suggestion(
          typeId: 12, // Căng thẳng
          quote: 'Vũ khí lớn nhất chống lại căng thẳng là khả năng của chúng ta lựa chọn một suy nghĩ thay vì một suy nghĩ khác.',
          songName: 'Weightless - Marconi Union',
          songLink: 'https://www.youtube.com/watch?v=UfcAVejslrU',
        ),
        Suggestion(
          typeId: 13, // Biết ơn
          quote: 'Lòng biết ơn biến những gì chúng ta có thành đủ, và hơn thế nữa. Nó biến sự từ chối thành sự chấp nhận, sự hỗn loạn thành trật tự, sự bối rối thành rõ ràng... Nó làm cho quá khứ của chúng ta có ý nghĩa, mang lại bình yên cho hiện tại, và tạo ra tầm nhìn cho tương lai.',
          songName: 'What a Wonderful World - Louis Armstrong',
          songLink: 'https://www.youtube.com/watch?v=rBrd_3VMC3c',
        ),
        Suggestion(
          typeId: 15, // Chán nản
          quote: 'Rồi chuyện này cũng sẽ qua đi.',
          songName: 'Here Comes the Sun - The Beatles',
          songLink: 'https://www.youtube.com/watch?v=KQetemT1sWc',
        ),
      ];

      for (final s in suggestions) {
        await db.insert(
          'Suggestions',
          s.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }
  }

  Future<void> checkAndInsertSampleData() async {
    await insertSampleEmotionTypes();
    await insertSampleSuggestions();
  }
}
