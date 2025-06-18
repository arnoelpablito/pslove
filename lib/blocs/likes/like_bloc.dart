import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:user_repository/user_repository.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';

part 'like_event.dart';
part 'like_state.dart';

class LikeBloc extends Bloc<LikeEvent, LikeState> {
  final LikesRepository likesRepo;
  final AuthenticationBloc auth; // pour récupérer current uid

  LikeBloc({required this.likesRepo, required this.auth})
    : super(LikeInitial()) {
    on<SendLikePressed>((e, emit) async {
      final me = auth.state.user!;
      await likesRepo.sendLike(me.userId, e.toUid);
      emit(LikeActionSuccess());
    });

    on<AcceptLikePressed>((e, emit) async {
      await likesRepo.acceptLike(e.like);
      emit(LikeActionSuccess());
    });

    on<DeclineLikePressed>((e, emit) async {
      await likesRepo.declineLike(e.like);
      emit(LikeActionSuccess());
    });
  }
}
