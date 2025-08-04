// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/emotion.dart';
//
// class FirestoreService {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;
//
//   /// 📤 Thêm cảm xúc mới
//   Future<void> addEmotion(Emotion emotion) async {
//     await _db.collection('emotions').add(emotion.toFirestoreMap());
//   }
//
//   /// 📝 Cập nhật cảm xúc (phải truyền id document)
//   Future<void> updateEmotion(String docId, Emotion emotion) async {
//     await _db.collection('emotions').doc(docId).update(emotion.toFirestoreMap());
//   }
//
//   /// ❌ Xoá cảm xúc
//   Future<void> deleteEmotion(String docId) async {
//     await _db.collection('emotions').doc(docId).delete();
//   }
//
//   /// 📥 Lấy danh sách cảm xúc của 1 user (realtime nếu dùng Stream)
//   Stream<List<Map<String, dynamic>>> getEmotionsByUser(String userId) {
//     return _db
//         .collection('emotions')
//         .where('userId', isEqualTo: userId)
//         .orderBy('date', descending: true)
//         .snapshots()
//         .map((snapshot) => snapshot.docs.map((doc) {
//       final data = doc.data();
//       data['docId'] = doc.id; // thêm docId nếu cần cập nhật/xoá
//       return data;
//     }).toList());
//   }
//
//   /// 📦 Nếu muốn lấy 1 lần (không realtime)
//   Future<List<Emotion>> getEmotionsOnce(String userId) async {
//     final query = await _db
//         .collection('emotions')
//         .where('userId', isEqualTo: userId)
//         .orderBy('date', descending: true)
//         .get();
//
//     return query.docs.map((doc) => Emotion.fromFirestore(doc.data())).toList();
//   }
// }
