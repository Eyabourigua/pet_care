/// Configuration Cloudinary (upload non signé).
/// On remplira les deux valeurs à l'étape Cloudinary.
class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'VOTRE_CLOUD_NAME',
  );

  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'VOTRE_UPLOAD_PRESET',
  );

  static const String folder = 'profile_photos';

  static bool get isConfigured =>
      !cloudName.startsWith('VOTRE_') && !uploadPreset.startsWith('VOTRE_');

  static Uri get uploadUri =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
}