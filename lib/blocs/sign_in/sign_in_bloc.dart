import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:user_repository/user_repository.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  final UserRepository _userRepository;

  SignInBloc({required UserRepository userRepository})
    : _userRepository = userRepository,
      super(const SignInState()) {
    on<EmailChanged>((event, emit) {
      emit(state.copyWith(email: event.email));
    });

    on<PasswordChanged>((event, emit) {
      emit(state.copyWith(password: event.password));
    });

    on<SignInSubmitted>(_onSubmitted);
    on<SignOutRequested>((event, emit) async {
      await _userRepository.logOut(); // ← methode logout de ton repo
      emit(const SignInState()); // ou emit(state.copyWith(...)) si tu veux
    });
  }

  Future<void> _onSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    emit(state.copyWith(status: SignInStatus.submitting));
    print('[SignInBloc] Trying sign-in with ${state.email}'); // DEBUG
    try {
      await _userRepository.signIn(state.email, state.password);
      emit(state.copyWith(status: SignInStatus.success));
      print('[SignInBloc] Sign-in SUCCESS'); // DEBUG
    } on FirebaseAuthException catch (e) {
      print('[SignInBloc] FirebaseAuthException: ${e.code}'); // DEBUG
      emit(state.copyWith(status: SignInStatus.failure, errorMessage: e.code));
    } catch (e) {
      print('[SignInBloc] Unknown error: $e'); // DEBUG
      emit(
        state.copyWith(
          status: SignInStatus.failure,
          errorMessage: 'unknown-error',
        ),
      );
    }
  }
}
