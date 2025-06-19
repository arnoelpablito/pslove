import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:user_repository/user_repository.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  late final StreamSubscription<MyUser?> _userSubscription;

  AuthenticationBloc({required this.userRepository})
    : super(const AuthenticationState.unknown()) {
    // Flux Firebase → AuthenticationUserChanged
    _userSubscription = userRepository.user.listen(
      (user) => add(AuthenticationUserChanged(user)),
    );

    /// Utilisateur changé (déjà présent dans ton code)
    on<AuthenticationUserChanged>((event, emit) {
      final myUser = event.user;
      if (myUser == null) {
        emit(const AuthenticationState.unauthenticated());
      } else {
        emit(AuthenticationState.authenticated(myUser));
      }
    });

    /// ────────────────────────────────────────────────────────────────
    /// NOUVEAU : demande de déconnexion
    /// ────────────────────────────────────────────────────────────────
    on<AuthenticationLogoutRequested>((event, emit) async {
      print('[Bloc] → emit unauthenticated');
      emit(const AuthenticationState.unauthenticated());
      await userRepository.logOut();
      print(
        '[Bloc] Firebase signOut terminé',
      ); // -> FirebaseAuth.instance.signOut()
      // Rien à émettre : le stream userRepository.user émettra `null`,
      // ce qui déclenchera AuthenticationUserChanged(null) et
      // mettra l’état à unauthenticated.
    });
  }

  @override
  Future<void> close() {
    _userSubscription.cancel();
    return super.close();
  }
}
