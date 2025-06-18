import 'package:cloud_firestore/cloud_firestore.dart';

class LikeEntity {
  final String fromUid;
  final String toUid;
  final DateTime timestamp;
  final bool accepted;
  final String? chatId;

  const LikeEntity({
    required this.fromUid,
    required this.toUid,
    required this.timestamp,
    required this.accepted,
    required this.chatId,
  });

  Map<String, Object?> toDocument() => {
        'fromUid': fromUid,
        'toUid': toUid,
        'timestamp': Timestamp.fromDate(timestamp),
        'accepted': accepted,
        'chatId': chatId,
      };

  static LikeEntity fromDocument(Map<String, dynamic> doc) => LikeEntity(
        fromUid: doc['fromUid'],
        toUid: doc['toUid'],
        timestamp: (doc['timestamp'] as Timestamp).toDate(),
        accepted: doc['accepted'] ?? false,
        chatId: doc['chatId'],
      );
}
