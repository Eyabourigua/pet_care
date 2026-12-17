import '../models/app_user.dart';

/// Contrat d'accès aux profils utilisateurs.
abstract interface class UserRepository {
  Stream<AppUser?> watchUser(String uid);

  Future<void> createIfMissing({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
  });

  Future<void> updateProfile(
    String uid, {
    String? displayName,
    String? photoUrl,
  });
}
