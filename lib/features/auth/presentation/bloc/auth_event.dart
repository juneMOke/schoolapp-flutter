import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Tick périodique (timer) : recalcule le mode de dégradation sans réseau
/// (ADR-010 D-08). Le temps ne peut que dégrader.
class AuthFreshnessTick extends AuthEvent {
  const AuthFreshnessTick();
}

/// Le serveur a révoqué la session (`userVersion` divergent, D-09) : wipe de la
/// **session** (jamais l'outbox) et retour à `unauthenticated`.
class AuthSessionRevoked extends AuthEvent {
  const AuthSessionRevoked();
}

/// Web : la session de cet onglet a pris fin dans un autre — déconnexion, ou
/// connexion d'un autre agent dans le stockage partagé du navigateur. Rien à
/// effacer (l'autre onglet l'a fait, ou y a écrit SA session) : l'onglet
/// revient à la connexion au lieu de signer ses requêtes avec le jeton d'un
/// autre agent.
class AuthSessionEndedElsewhere extends AuthEvent {
  const AuthSessionEndedElsewhere();
}

/// Le refresh token est expiré/rejeté (D-07/§7.2) : reconnexion interactive
/// obligatoire.
class AuthRefreshExpired extends AuthEvent {
  const AuthRefreshExpired();
}

/// Entrer dans une autre école du compte. Le serveur a déjà répondu
/// ([SchoolSwitcher.prepare]) : il ne reste qu'à fermer l'une et ouvrir l'autre.
class AuthSchoolEntered extends AuthEvent {
  final SchoolEntry entry;

  /// L'adresse à ouvrir dans l'école ; `null` = son accueil.
  final String? landing;

  const AuthSchoolEntered(this.entry, {this.landing});

  @override
  List<Object?> get props => [entry, landing];
}

/// « Toutes mes écoles » : quitter l'école sans se déconnecter.
class AuthSchoolListRequested extends AuthEvent {
  const AuthSchoolListRequested();
}

class AuthResetPasswordRequested extends AuthEvent {
  final String email;
  final String newPassword;
  final String otpToken;

  const AuthResetPasswordRequested({
    required this.email,
    required this.newPassword,
    required this.otpToken,
  });

  @override
  List<Object?> get props => [email, newPassword, otpToken];
}
