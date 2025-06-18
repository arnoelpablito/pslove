part of 'like_bloc.dart';

sealed class LikeState extends Equatable {
  const LikeState();
  @override
  List<Object?> get props => [];
}

class LikeInitial extends LikeState {}

class LikeActionSuccess extends LikeState {}
