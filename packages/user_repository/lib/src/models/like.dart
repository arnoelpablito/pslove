import '../entities/entities.dart';

class Like {
  final String fromUid;
  final String toUid;
  final DateTime timestamp; // Firestore server time
  final bool accepted; // = true quand le destinataire clique « Parler »
  final String? chatId; // id du salon créé le cas échéant

  const Like({
    required this.fromUid,
    required this.toUid,
    required this.timestamp,
    this.accepted = false,
    this.chatId,
  });

  factory Like.fromEntity(LikeEntity e) => Like(
        fromUid: e.fromUid,
        toUid: e.toUid,
        timestamp: e.timestamp,
        accepted: e.accepted,
        chatId: e.chatId,
      );

  LikeEntity toEntity() => LikeEntity(
        fromUid: fromUid,
        toUid: toUid,
        timestamp: timestamp,
        accepted: accepted,
        chatId: chatId,
      );
}
