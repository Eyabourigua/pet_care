import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../services/image_storage_service.dart';
import 'base_viewmodel.dart';

/// ViewModel du profil : affiche et modifie le nom et la photo.
class ProfileViewModel extends BaseViewModel {
  final UserRepository _users;
  final ImageStorageService _images;
  final User _authUser;
  StreamSubscription<AppUser?>? _sub;

  AppUser? _user;
  AppUser? get user => _user;

  ProfileViewModel({
    required UserRepository userRepository,
    required ImageStorageService imageStorage,
    required User authUser,
  }) : _users = userRepository,
       _images = imageStorage,
       _authUser = authUser {
    _listen();
  }

  void _listen() {
    _sub = _users.watchUser(_authUser.uid).listen((u) async {
      if (u == null) {
        // Profil absent (ex. compte créé avant l'app) : on le crée.
        await _users.createIfMissing(
          uid: _authUser.uid,
          email: _authUser.email ?? '',
          displayName: _authUser.displayName ?? '',
          photoUrl: _authUser.photoURL,
        );
        return;
      }
      _user = u;
      safeNotify();
    });
  }

  Future<bool> updateName(String name) => runTask(() async {
    await _users.updateProfile(_authUser.uid, displayName: name.trim());
    await _authUser.updateDisplayName(name.trim());
  });

  Future<bool> updatePhoto(File file) => runTask(() async {
    final url = await _images.uploadImage(file);
    await _users.updateProfile(_authUser.uid, photoUrl: url);
    await _authUser.updatePhotoURL(url);
  });

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
