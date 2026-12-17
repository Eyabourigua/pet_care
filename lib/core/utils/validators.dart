/// Validateurs de formulaires réutilisables.
///
/// Chaque méthode retourne `null` si la valeur est valide,
/// sinon un message d'erreur compréhensible en français.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w.+-]+@([\w-]+\.)+[a-zA-Z]{2,}$',
  );

  static const int minPasswordLength = 6;

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "L'adresse email est obligatoire.";
    if (!_emailRegex.hasMatch(v)) return "L'adresse email n'est pas valide.";
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Le mot de passe est obligatoire.';
    if (v.length < minPasswordLength) {
      return 'Mot de passe trop court ($minPasswordLength caractères minimum).';
    }
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Veuillez confirmer le mot de passe.';
      }
      if (value != original()) return 'Les mots de passe ne correspondent pas.';
      return null;
    };
  }

  static String? displayName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Le nom est obligatoire.';
    if (v.length < 2) return 'Le nom doit contenir au moins 2 caractères.';
    if (v.length > 40) return 'Le nom ne doit pas dépasser 40 caractères.';
    return null;
  }

  static String? requiredField(String? value, {String field = 'Ce champ'}) {
    if (value == null || value.trim().isEmpty) return '$field est obligatoire.';
    return null;
  }
}
