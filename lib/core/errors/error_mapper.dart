import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// Traduit les erreurs techniques (Firebase, réseau…) en messages clairs.
class ErrorMapper {
  ErrorMapper._();

  static AppException fromAuth(FirebaseAuthException e) {
    final message = switch (e.code) {
      'email-already-in-use' => 'Cet email est déjà utilisé.',
      'invalid-email' => "L'adresse email n'est pas valide.",
      'weak-password' => 'Mot de passe trop court ou trop faible.',
      'user-not-found' => 'Aucun compte ne correspond à cet email.',
      'wrong-password' ||
      'invalid-credential' ||
      'INVALID_LOGIN_CREDENTIALS' => 'Email ou mot de passe incorrect.',
      'user-disabled' => 'Ce compte a été désactivé.',
      'too-many-requests' =>
        'Trop de tentatives. Réessayez dans quelques minutes.',
      'network-request-failed' =>
        'Pas de connexion internet. Vérifiez votre réseau.',
      'requires-recent-login' =>
        'Veuillez vous reconnecter pour effectuer cette action.',
      'account-exists-with-different-credential' =>
        'Un compte existe déjà avec cet email via une autre méthode.',
      'operation-not-allowed' =>
        "Cette méthode de connexion n'est pas activée dans Firebase.",
      _ => e.message ?? "Erreur d'authentification (${e.code}).",
    };
    return AppException(message, code: e.code);
  }

  static AppException fromFirestore(FirebaseException e) {
    final message = switch (e.code) {
      'permission-denied' => "Vous n'avez pas accès à ces données.",
      'unavailable' => 'Service indisponible. Vérifiez votre connexion.',
      'not-found' => "L'élément demandé n'existe plus.",
      _ => e.message ?? 'Erreur de base de données (${e.code}).',
    };
    return AppException(message, code: e.code);
  }

  static AppException from(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) return fromAuth(error);
    if (error is FirebaseException) return fromFirestore(error);
    return const AppException('Une erreur inattendue est survenue.');
  }
}
