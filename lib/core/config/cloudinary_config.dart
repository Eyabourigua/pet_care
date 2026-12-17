/// Configuration Cloudinary (upload non signé).
///
/// 1. Créez un compte sur https://cloudinary.com
/// 2. Settings > Upload > Upload presets > "Add upload preset"
///    avec Signing mode = **Unsigned**.
/// 3. Renseignez les deux valeurs ci-dessous, ou passez-les au build :
///    flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx --dart-define=CLOUDINARY_UPLOAD_PRESET=yyy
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
