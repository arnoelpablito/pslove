import 'package:equatable/equatable.dart';

/// Base class for all authentication‑related events
abstract class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();
  @override
  List<Object?> get props => [];
}

/// Triggered once at app start‑up to check the current user.
class AppStarted extends AuthenticationEvent {
  const AppStarted();
}

/// Triggered internally whenever FirebaseAuth emits a new [User?].
class AuthenticationUserChanged extends AuthenticationEvent {
  const AuthenticationUserChanged(this.uid);
  final String? uid; // `null` → utilisateur déconnecté
  @override
  List<Object?> get props => [uid];
}

/// Demande explicite de déconnexion.
class LoggedOut extends AuthenticationEvent {
  const LoggedOut();
}
