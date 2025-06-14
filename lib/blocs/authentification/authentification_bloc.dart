import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'authentication_event.dart';
import 'authentication_state.dart';

/// BLoC central pour suivre l’état de connexion Firebase.
///
/// ┌────────────────────────────────────────┐
/// │  UI  ──▶  AuthEvent  ──▶  AuthBloc     │
/// │        ◀─ AuthState  ◀───             │
/// └────────────────────────────────────────┘
class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc({FirebaseAuth? firebaseAuth})
    : _auth = firebaseAuth ?? FirebaseAuth.instance,
      super(const AuthenticationInitial()) {
    // Mapping des événements
    on<AppStarted>(_onAppStarted);
    on<AuthenticationUserChanged>(_onUserChanged);
    on<LoggedOut>(_onLoggedOut);

    // Écoute du stream FirebaseAuth et déclenche un event à chaque changement
    _authSub = _auth.authStateChanges().listen((user) {
      add(AuthenticationUserChanged(user?.uid));
    });
  }

  final FirebaseAuth _auth;
  late final StreamSubscription<User?> _authSub;

  // ——————————————————— handlers ———————————————————
  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(const AuthenticationLoading());
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      emit(Authenticated(currentUser.uid));
    } else {
      emit(const Unauthenticated());
    }
  }

  void _onUserChanged(
    AuthenticationUserChanged event,
    Emitter<AuthenticationState> emit,
  ) {
    if (event.uid != null) {
      emit(Authenticated(event.uid!));
    } else {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onLoggedOut(
    LoggedOut event,
    Emitter<AuthenticationState> emit,
  ) async {
    await _auth.signOut();
    emit(const Unauthenticated());
  }

  // ——————————————————— override ———————————————————
  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
