import 'package:pet_care/core/errors/app_exception.dart';
import 'package:pet_care/repositories/auth_repository.dart';
import 'package:pet_care/viewmodels/auth_viewmodel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faux repository : grâce à l'interface, le ViewModel est testable
/// sans Firebase.
class FakeAuthRepository implements AuthRepository {
  bool failNext = false;

  @override
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (failNext) throw const AppException('Email ou mot de passe incorrect.');
    throw UnimplementedError();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('expose le message d\'erreur et arrête le chargement', () async {
    final repo = FakeAuthRepository()..failNext = true;
    final vm = AuthViewModel(repo);

    final ok = await vm.signIn('a@b.com', 'mauvais');

    expect(ok, isFalse);
    expect(vm.isLoading, isFalse);
    expect(vm.errorMessage, 'Email ou mot de passe incorrect.');
  });

  test('réinitialisation réussie sans erreur', () async {
    final vm = AuthViewModel(FakeAuthRepository());
    expect(await vm.sendPasswordReset('a@b.com'), isTrue);
    expect(vm.errorMessage, isNull);
  });
}
