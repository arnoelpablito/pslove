part of 'like_bloc.dart';

/// ---------------------------------------------------------------------------
/// États possibles émis par le LikeBloc
/// ---------------------------------------------------------------------------
abstract class LikeState extends Equatable {
  const LikeState();

  @override
  List<Object?> get props => [];
}

/// État initial (aucune action en cours)
class LikeInitial extends LikeState {}

/// Action terminée avec succès (send / accept / decline)
class LikeActionSuccess extends LikeState {}

/// Action ayant échoué : `error` contient l'exception capturée
class LikeActionError extends LikeState {
  final Object error;
  const LikeActionError(this.error);

  @override
  List<Object?> get props => [error];
}
