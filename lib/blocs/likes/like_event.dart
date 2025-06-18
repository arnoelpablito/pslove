part of 'like_bloc.dart';

// like_event.dart
sealed class LikeEvent extends Equatable {
  const LikeEvent();
}

class SendLikePressed extends LikeEvent {
  final String toUid;
  const SendLikePressed(this.toUid);
  @override
  List<Object?> get props => [toUid];
}

class AcceptLikePressed extends LikeEvent {
  final Like like;
  const AcceptLikePressed(this.like);
  @override
  List<Object?> get props => [like];
}

class DeclineLikePressed extends LikeEvent {
  final Like like;
  const DeclineLikePressed(this.like);
  @override
  List<Object?> get props => [like];
}
