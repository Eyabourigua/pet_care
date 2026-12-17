import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import 'auth_repository.dart';
import 'user_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final UserRepository _users;
  bool _googleInitialized = false;

  FirebaseAuthRepository({
    required UserRepository userRepository,
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  }) : _users = userRepository,
       _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  @override
  Stream<User?> authStateChanges() => _auth.userChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<User> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      await _users.createIfMissing(
        uid: user.uid,
        email: user.email ?? email.trim(),
        displayName: name.trim(),
      );
      await user.sendEmailVerification();
      return user;
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  @override
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user!;
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  @override
  Future<User?> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AppException('Impossible de récupérer le jeton Google.');
      }
      final cred = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      final user = cred.user!;
      await _users.createIfMissing(
        uid: user.uid,
        email: user.email ?? account.email,
        displayName: user.displayName ?? account.displayName ?? '',
        photoUrl: user.photoURL,
      );
      return user;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw AppException(
        'Connexion Google impossible : ${e.description ?? e.code.name}',
      );
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  @override
  Future<void> signOut() async {
    if (_googleInitialized) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }
}
