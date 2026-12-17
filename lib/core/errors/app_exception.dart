/// Exception métier unique remontée par les repositories vers les ViewModels.
/// Le [message] est déjà traduit et prêt à être affiché à l'utilisateur.
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}
