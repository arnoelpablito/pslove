import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'sign_up_event.dart';
import 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc({FirebaseAuth? firebaseAuth})
    : _auth = firebaseAuth ?? FirebaseAuth.instance,
      super(const SignUpState()) {
    on<SignUpEmailChanged>((e, emit) => emit(state.copyWith(email: e.email)));
    on<SignUpPasswordChanged>(
      (e, emit) => emit(state.copyWith(password: e.password)),
    );
    on<SignUpSubmitted>(_onSubmitted);
  }

  final FirebaseAuth _auth;

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    emit(state.copyWith(status: SignUpStatus.submitting));
    try {
      await _auth.createUserWithEmailAndPassword(
        email: state.email.trim(),
        password: state.password.trim(),
      );
      emit(state.copyWith(status: SignUpStatus.success));
    } on FirebaseAuthException catch (e) {
      emit(
        state.copyWith(status: SignUpStatus.failure, errorMessage: e.message),
      );
    }
  }
}
