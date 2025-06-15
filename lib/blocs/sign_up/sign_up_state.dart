import 'package:equatable/equatable.dart';

class SignUpState extends Equatable {
  const SignUpState({
    this.email = '',
    this.password = '',
    this.status = SignUpStatus.initial,
    this.errorMessage,
  });

  final String email;
  final String password;
  final SignUpStatus status;
  final String? errorMessage;

  SignUpState copyWith({
    String? email,
    String? password,
    SignUpStatus? status,
    String? errorMessage,
  }) {
    return SignUpState(
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [email, password, status, errorMessage];
}

enum SignUpStatus { initial, submitting, success, failure }
