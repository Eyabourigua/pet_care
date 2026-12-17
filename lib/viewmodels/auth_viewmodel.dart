import '../repositories/auth_repository.dart';
import 'base_viewmodel.dart';

/// ViewModel des écrans d'authentification
/// (connexion, inscription, mot de passe oublié, vérification d'email).
class AuthViewModel extends BaseViewModel {
  final AuthRepository _repo;

  AuthViewModel(this._repo);

  String? get currentEmail => _repo.currentUser?.email;

  Future<bool> signIn(String email, String password) =>
      runTask(() => _repo.signInWithEmail(email: email, password: password));

  Future<bool> signUp(String name, String email, String password) => runTask(
        () => _repo.signUpWithEmail(name: name, email: email, password: password),
      );

  Future<bool> signInWithGoogle() => runTask(_repo.signInWithGoogle);

  Future<bool> sendPasswordReset(String email) =>
      runTask(() => _repo.sendPasswordResetEmail(email));

  Future<bool> resendVerification() => runTask(_repo.sendEmailVerification);

  /// Retourne true si l'email est désormais vérifié.
  Future<bool> checkEmailVerified() async {
    var verified = false;
    await runTask(() async {
      verified = await _repo.reloadAndCheckEmailVerified();
    });
    return verified;
  }

  Future<void> signOut() => runTask(_repo.signOut);
}