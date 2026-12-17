import 'dart:io';

/// Contrat de stockage d'images (implémenté par Cloudinary).
abstract interface class ImageStorageService {
  /// Envoie l'image et retourne son URL publique sécurisée (https).
  Future<String> uploadImage(File file, {String? folder});
}
