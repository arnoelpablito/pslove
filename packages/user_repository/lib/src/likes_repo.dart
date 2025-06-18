// lib/src/likes_repo.dart
// -----------------------------------------------------------------------------
// Repository dédié à la gestion des « likes » (sens unidirectionnel) et de leur
// acceptation éventuelle dans Firestore. Compatible avec l’architecture BLoC
// mise en place dans pslove.
// -----------------------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/models.dart';
import 'entities/entities.dart';

/// [LikesRepository] is the single source of truth for every operation related
/// to *likes* between users: sending a like, listening to incoming likes,
/// accepting or declining one, and checking whether a like already exists.
class LikesRepository {
  LikesRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ---------------------------------------------------------------------------
  //                              Create a like
  // ---------------------------------------------------------------------------
  /// Writes a new like document in `/likes/{fromUid_toUid}`. If the document
  /// already exists, this method silently ignores the write (idempotent).
  Future<void> sendLike(String fromUid, String toUid) async {
    final docRef = _db.collection('likes').doc('{$fromUid}_$toUid');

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
  //                        Stream of likes received by user
  // ---------------------------------------------------------------------------
  /// Returns a realtime stream of [Like] objects where the current user is the
  /// recipient (`toUid == myUid`). Most recent likes appear first.
  Stream<List<Like>> incomingLikes(String myUid) => _db
      .collection('likes')
      .where('toUid', isEqualTo: myUid)
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((query) => query.docs
          .map((doc) => Like.fromEntity(LikeEntity.fromDocument(doc.data())))
          .toList());

  // ---------------------------------------------------------------------------
  //                        Accept or decline an incoming like
  // ---------------------------------------------------------------------------
  /// The recipient accepts a like: a chat document is created in `/chats`, the
  /// like is flagged as `accepted = true`, and the chatId is stored in the like
  /// document. Returns the generated chatId.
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

  /// Deletes an incoming like (decline).
  Future<void> declineLike(Like like) =>
      _db.collection('likes').doc('${like.fromUid}_${like.toUid}').delete();

  // ---------------------------------------------------------------------------
  //                       Auxiliary: has user already liked ?
  // ---------------------------------------------------------------------------
  /// Returns a stream emitting `true` if *fromUid* has already liked *toUid*.
  Stream<bool> hasLiked(String fromUid, String toUid) => _db
      .collection('likes')
      .doc('${fromUid}_${toUid}')
      .snapshots()
      .map((snap) => snap.exists);
}
