import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'sign_in_event.dart';
import 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc({FirebaseAuth? firebaseAuth})
    : _auth = firebaseAuth ?? FirebaseAuth.instance,
      super(const SignInState()) {
    on<EmailChanged>((e, emit) => emit(state.copyWith(email: e.email)));
    on<PasswordChanged>(
      (e, emit) => emit(state.copyWith(password: e.password)),
    );
    on<SignInSubmitted>(_onSubmitted);
  }

  final FirebaseAuth _auth;

  Future<void> _onSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    emit(state.copyWith(status: SignInStatus.submitting));
    try {
      await _auth.signInWithEmailAndPassword(
        email: state.email.trim(),
        password: state.password.trim(),
      );
      emit(state.copyWith(status: SignInStatus.success));
    } on FirebaseAuthException catch (e) {
      emit(
        state.copyWith(status: SignInStatus.failure, errorMessage: e.message),
      );
    }
  }
}
