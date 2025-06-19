import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ---------------------------------------------------------------------------
///  Modèle minimal représentant une **conversation** dans la liste Messages
/// ---------------------------------------------------------------------------
class ConversationSummary {
  final String chatId;
  final String otherUid;
  final String lastMessage;
  final DateTime updatedAt;

  const ConversationSummary({
    required this.chatId,
    required this.otherUid,
    required this.lastMessage,
    required this.updatedAt,
  });
}

/// ---------------------------------------------------------------------------
///  ChatRepository – toutes les opérations Firestore liées aux conversations
/// ---------------------------------------------------------------------------
class ChatRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ChatRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // -------------------------------------------------------------------------
  // 1️⃣  Assure l'existence d'un chat entre deux UID (sinon le crée)
  // -------------------------------------------------------------------------
  Future<String> ensureChat(String uid1, String uid2) async {
    final existing = await _firestore
        .collection('chats')
        .where('participants', arrayContains: uid1)
        .get();

    for (final doc in existing.docs) {
      final participants = List<String>.from(doc['participants'] as List);
      if (participants.contains(uid2)) return doc.id; // ✅ déjà présent
    }

    // 🆕 Création (invisible tant que lastMessage est vide)
    final ref = await _firestore.collection('chats').add({
      'participants': [uid1, uid2],
      'lastMessage': '',
      'lastSender': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // -------------------------------------------------------------------------
  // 2️⃣  Stream des conversations où AU MOINS UN message a été écrit
  //     ➜ Seul critère : lastMessage non vide (pas d'index requis)
  // -------------------------------------------------------------------------
  Stream<List<ConversationSummary>> myConversations() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((qs) {
      final list = qs.docs
          .where((d) => (d['lastMessage'] as String?)?.isNotEmpty == true)
          .map((d) => _toSummary(d, uid))
          .toList();

      // tri local (plus récent d'abord)
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    });
  }

  ConversationSummary _toSummary(
      DocumentSnapshot<Map<String, dynamic>> doc, String meUid) {
    final data = doc.data()!;
    final participants = List<String>.from(data['participants'] as List);
    final otherUid =
        participants.firstWhere((u) => u != meUid, orElse: () => '');
    return ConversationSummary(
      chatId: doc.id,
      otherUid: otherUid,
      lastMessage: data['lastMessage'] as String? ?? '',
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // -------------------------------------------------------------------------
  // 3️⃣  Envoi de message : écrit dans la sous-collection + MAJ du résumé
  // -------------------------------------------------------------------------
  Future<void> sendMessage(String chatId, String text) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || text.trim().isEmpty) return;

    final chatRef = _firestore.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    await _firestore.runTransaction((tx) async {
      tx.set(msgRef, {
        'sender': uid,
        'text': text,
        'sentAt': FieldValue.serverTimestamp(),
      });
      tx.update(chatRef, {
        'lastMessage': text,
        'lastSender': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // -------------------------------------------------------------------------
  // 4️⃣  Stream continu des messages d'un chat (ascendant par date)
  // -------------------------------------------------------------------------
  Stream<List<Map<String, dynamic>>> messagesStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt')
        .snapshots()
        .map((qs) => qs.docs
            .map((d) => {
                  ...d.data(),
                  'id': d.id,
                })
            .toList());
  }
}
