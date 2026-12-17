import 'package:firebase_auth/firebase_auth.dart';

/// Contrat d'authentification. Les ViewModels dépendent de cette interface,
/// pas de l'implémentation Firebase : on peut la remplacer (ou la simuler
/// dans les tests) sans toucher à l'interface utilisateur.
abstract interface class AuthRepository {
  /// Flux de l'utilisateur connecté (null si déconnecté).
  /// Firebase persiste la session : l'utilisateur reste connecté au redémarrage.
  Stream<User?> authStateChanges();

  User? get currentUser;

  Future<User> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<User> signInWithEmail({
    required String email,
    required String password,
  });

  Future<User?> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> sendEmailVerification();

  /// Recharge l'utilisateur et indique si son email est vérifié.
  Future<bool> reloadAndCheckEmailVerified();

  Future<void> signOut();
}
