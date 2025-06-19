import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:user_repository/user_repository.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';

part 'like_event.dart';
part 'like_state.dart';

class LikeBloc extends Bloc<LikeEvent, LikeState> {
  final LikesRepository likesRepo;
  final AuthenticationBloc auth;

  LikeBloc({required this.likesRepo, required this.auth})
    : super(LikeInitial()) {
    // -----------------------------------------------------------------------
    // Envoi d'un like --------------------------------------------------------
    // -----------------------------------------------------------------------
    on<SendLikePressed>((e, emit) async {
      try {
        final me = auth.state.user!;
        await likesRepo.sendLike(me.userId, e.toUid);
        emit(LikeActionSuccess());
      } catch (err) {
        emit(LikeActionError(err));
      }
    });

    // -----------------------------------------------------------------------
    // Acceptation d'un like --------------------------------------------------
    // -----------------------------------------------------------------------
    on<AcceptLikePressed>((e, emit) async {
      try {
        // e.like.chatId doit être renseigné avant de dispatcher cet événement
        final fromUid = e.like.fromUid;
        final toUid = e.like.toUid;
        final chatId = e.like.chatId!;
        await likesRepo.acceptLike(
          fromUid: fromUid,
          toUid: toUid,
          chatId: chatId,
        );
        emit(LikeActionSuccess());
      } catch (err) {
        emit(LikeActionError(err));
      }
    });

    // -----------------------------------------------------------------------
    // Refus d'un like --------------------------------------------------------
    // -----------------------------------------------------------------------
    on<DeclineLikePressed>((e, emit) async {
      try {
        await likesRepo.declineLike(e.like);
        emit(LikeActionSuccess());
      } catch (err) {
        emit(LikeActionError(err));
      }
    });
  }
}
