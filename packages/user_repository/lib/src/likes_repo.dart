// lib/src/likes_repo.dart – version mise à jour pour prise en charge de l'acceptation de Like
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/models.dart';
import 'entities/entities.dart';

class LikesRepository {
  LikesRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ---------------------------------------------------------------------------
  // Create a like
  // ---------------------------------------------------------------------------
  Future<void> sendLike(String fromUid, String toUid) async {
    final docRef = _db.collection('likes').doc('${fromUid}_${toUid}');

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists) {
        tx.set(docRef, {
          'fromUid': fromUid,
          'toUid': toUid,
          'timestamp': FieldValue.serverTimestamp(),
          'accepted': false,
          'chatId': null,
        });
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Stream of likes received by user (sans orderBy)
  // ---------------------------------------------------------------------------
  Stream<List<Like>> incomingLikes(String myUid) => _db
      .collection('likes')
      .where('toUid', isEqualTo: myUid)
      //.orderBy('timestamp', descending: true) // peut être réactivé avec index composite
      .snapshots()
      .map((query) => query.docs
          .map((doc) => Like.fromEntity(LikeEntity.fromDocument(doc.data())))
          .toList());

  // ---------------------------------------------------------------------------
  // Accept a like: mise à jour du flag et rattachement au chat existant
  // ---------------------------------------------------------------------------
  Future<void> acceptLike({
    required String fromUid,
    required String toUid,
    required String chatId,
  }) async {
    final docId = '${fromUid}_$toUid';
    await _db.collection('likes').doc(docId).update({
      'accepted': true,
      'chatId': chatId,
    });
  }

  // ---------------------------------------------------------------------------
  // Decline a like
  // ---------------------------------------------------------------------------
  Future<void> declineLike(Like like) async {
    final docId = '${like.fromUid}_${like.toUid}';
    await _db.collection('likes').doc(docId).delete();
  }

  // ---------------------------------------------------------------------------
  // hasLiked
  // ---------------------------------------------------------------------------
  Stream<bool> hasLiked(String fromUid, String toUid) => _db
      .collection('likes')
      .doc('${fromUid}_${toUid}')
      .snapshots()
      .map((snap) => snap.exists);
}
