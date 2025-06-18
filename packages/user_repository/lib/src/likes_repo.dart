// lib/src/likes_repo.dart – version sans orderBy pour éviter l'index composite
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/models.dart';
import 'entities/entities.dart';

class LikesRepository {
  LikesRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ---------------------------------------------------------------------------
  // Create a like ----------------------------------------------------------------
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
      //.orderBy('timestamp', descending: true) // supprimé pour éviter l'index
      .snapshots()
      .map((query) => query.docs
          .map((doc) => Like.fromEntity(LikeEntity.fromDocument(doc.data())))
          .toList());

  // ---------------------------------------------------------------------------
  // Accept or decline
  // ---------------------------------------------------------------------------
  Future<String> acceptLike(Like like) async {
    final chatRef = await _db.collection('chats').add({
      'participants': [like.fromUid, like.toUid],
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('likes').doc('${like.fromUid}_${like.toUid}').update({
      'accepted': true,
      'chatId': chatRef.id,
    });

    return chatRef.id;
  }

  Future<void> declineLike(Like like) =>
      _db.collection('likes').doc('${like.fromUid}_${like.toUid}').delete();

  // ---------------------------------------------------------------------------
  // hasLiked
  // ---------------------------------------------------------------------------
  Stream<bool> hasLiked(String fromUid, String toUid) => _db
      .collection('likes')
      .doc('${fromUid}_${toUid}')
      .snapshots()
      .map((snap) => snap.exists);
}
