import 'package:equatable/equatable.dart';

/// Base class for all authentication states.
abstract class AuthenticationState extends Equatable {
  const AuthenticationState();
  @override
  List<Object?> get props => [];
}

/// L’app vient de démarrer ; on ne sait pas encore si l’utilisateur est connecté.
class AuthenticationInitial extends AuthenticationState {
  const AuthenticationInitial();
}

/// On interroge Firebase : petit loader UI éventuel.
class AuthenticationLoading extends AuthenticationState {
  const AuthenticationLoading();
}

/// Utilisateur authentifié : on expose son UID.
class Authenticated extends AuthenticationState {
  const Authenticated(this.uid);
  final String uid;
  @override
  List<Object?> get props => [uid];
}

/// Aucun utilisateur connecté.
class Unauthenticated extends AuthenticationState {
  const Unauthenticated();
}

/// Erreur inattendue (réseau, Firebase down…).
class AuthenticationFailure extends AuthenticationState {
  const AuthenticationFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
