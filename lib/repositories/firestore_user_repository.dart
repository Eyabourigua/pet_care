import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/error_mapper.dart';
import '../models/app_user.dart';
import 'user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  final FirebaseFirestore _db;

  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<AppUser?> watchUser(String uid) => _doc(uid).snapshots().map(
        (snap) => snap.exists ? AppUser.fromMap(snap.id, snap.data()!) : null,
      );

  @override
  Future<void> createIfMissing({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
  }) async {
    try {
      final ref = _doc(uid);
      final snap = await ref.get();
      if (snap.exists) return;
      await ref.set({
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }

  @override
  Future<void> updateProfile(
    String uid, {
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      await _doc(uid).update({
        if (displayName != null) 'displayName': displayName,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw ErrorMapper.from(e);
    }
  }
}