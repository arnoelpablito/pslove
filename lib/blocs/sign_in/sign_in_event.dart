import 'package:equatable/equatable.dart';

abstract class SignInEvent extends Equatable {
  const SignInEvent();
  @override
  List<Object?> get props => [];
}

class EmailChanged extends SignInEvent {
  const EmailChanged(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

class PasswordChanged extends SignInEvent {
  const PasswordChanged(this.password);
  final String password;
  @override
  List<Object?> get props => [password];
}

class SignInSubmitted extends SignInEvent {
  const SignInSubmitted();
}
