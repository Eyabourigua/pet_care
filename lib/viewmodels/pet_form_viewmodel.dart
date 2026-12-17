import 'dart:io';

import '../core/errors/app_exception.dart';
import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import '../services/image_storage_service.dart';
import 'base_viewmodel.dart';

/// Ajout ou modification d'un animal (avec photo sur Cloudinary).
class PetFormViewModel extends BaseViewModel {
  final PetRepository _repo;
  final ImageStorageService _images;
  final Pet? initial;

  File? _newPhoto;
  File? get newPhoto => _newPhoto;

  PetFormViewModel(this._repo, this._images, {this.initial});

  bool get isEditing => initial != null;

  void setPhoto(File? file) {
    _newPhoto = file;
    safeNotify();
  }

  /// Enregistre l'animal. [isOnline] évite de lancer un upload voué à l'échec.
  Future<bool> save(Pet pet, {required bool isOnline}) => runTask(() async {
        var toSave = pet.copyWith(photoUrl: initial?.photoUrl);
        final photo = _newPhoto;
        if (photo != null) {
          if (!isOnline) {
            throw const AppException(
              "Pas de connexion : impossible d'envoyer la photo. "
              'Retirez-la ou réessayez plus tard.',
            );
          }
          final url = await _images.uploadImage(photo, folder: 'pet_photos');
          toSave = toSave.copyWith(photoUrl: url);
        }
        if (isEditing) {
          await _repo.updatePet(toSave.copyWith(id: initial!.id));
        } else {
          await _repo.addPet(toSave);
        }
      });
}