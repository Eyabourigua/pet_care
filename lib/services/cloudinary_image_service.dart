import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config/cloudinary_config.dart';
import '../core/errors/app_exception.dart';
import 'image_storage_service.dart';

/// Upload non signé vers Cloudinary via son API REST.
class CloudinaryImageService implements ImageStorageService {
  final http.Client _client;

  CloudinaryImageService({http.Client? client})
    : _client = client ?? http.Client();

  @override
  Future<String> uploadImage(File file, {String? folder}) async {
    if (!CloudinaryConfig.isConfigured) {
      throw const AppException(
        "Cloudinary n'est pas configuré (cloud name / upload preset).",
      );
    }
    try {
      final request = http.MultipartRequest('POST', CloudinaryConfig.uploadUri)
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
        ..fields['folder'] = folder ?? CloudinaryConfig.folder
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200) {
        final error =
            (body['error'] as Map?)?['message'] ?? response.statusCode;
        throw AppException("Échec de l'envoi de l'image : $error");
      }
      return body['secure_url'] as String;
    } on SocketException {
      throw const AppException(
        "Pas de connexion internet : impossible d'envoyer l'image.",
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException("Échec de l'envoi de l'image. Réessayez.");
    }
  }
}
